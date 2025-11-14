package calabozos

import org.scalatest.freespec.AnyFreeSpec
import org.scalatest.matchers.should.Matchers.*

class HeroeTests extends AnyFreeSpec {

  "métodos de Heroe" - {

    "subir de nivel cambia características" in {
      val caracteristicasIniciales = Caracteristicas(10, 10, 0)
      val caracteristicasFinales = caracteristicasIniciales.copy(nivel = caracteristicasIniciales.nivel + 1)
      val heroe = Heroe(caracteristicasIniciales, 100, Guerrero, Introvertido, heroico)

      val heroeSubidoDeNivel = heroe.subirNivel(1)
      heroeSubidoDeNivel.caracteristicas should not be caracteristicasIniciales
      heroeSubidoDeNivel.caracteristicas shouldBe caracteristicasFinales
    }

    "si sobrevive al daño se devuelve" in {
      val heroe = Heroe(Caracteristicas(10, 10, 0), 100, Guerrero, Introvertido, heroico)
      val danioNoMortal = 90
      val heroePresente = heroe.recibirDanio(danioNoMortal)
      heroePresente.get.salud shouldBe 10
    }

    "si NO sobrevive al daño NO se devuelve" in {
      val heroe = Heroe(Caracteristicas(10, 10, 0), 100, Guerrero, Introvertido, heroico)
      val danioMortal = 110
      val heroePresente = heroe.recibirDanio(danioMortal)
      heroePresente.isSuccess shouldBe false
    }

    "estaMuerto devuelve true cuando la salud es 0" in {
      assertThrows[IllegalArgumentException] {
        Heroe(Caracteristicas(5, 5, 1), 0, Guerrero, Introvertido, heroico)
      }
    }

    "estaMuerto devuelve true cuando la salud es menor a 0" in {
      assertThrows[IllegalArgumentException]{
        Heroe(Caracteristicas(5, 5, 1), -1, Guerrero, Introvertido, heroico)
      }
    }
  }

  "métodos de Trabajos" - {

    "Guerrero aumenta su fuerza con el nivel" in {
      val c = Caracteristicas(fuerza = 10, velocidad = 5, nivel = 2)
      Guerrero.fuerza(c) shouldBe (10 * (1 + 0.2 * 2)).toInt
    }

    "Ladrón incrementa habilidad de manos según nivel" in {
      val ladron = Ladron(habilidadManosBase = 5)
      ladron.habilidadManos(Caracteristicas(10, 10, 3)) shouldBe Some(5 + 3 * 3)
    }

    "Mago obtiene solo los hechizos que su nivel permite" in {
      val hechizo1 = vislumbrar
      val hechizo2 = new Hechizo {}
      val hechizo3 = new Hechizo {}
      val hechizos = Map(1 -> hechizo1, 3 -> hechizo2, 5 -> hechizo3)
      val mago = Mago(hechizos)
      mago.hechizos(Caracteristicas(10, 10, 3)) shouldBe Set(hechizo1, hechizo2)
    }

    "Mago sin hechizos conocidos devuelve conjunto vacío" in {
      val mago = Mago(Map.empty)
      mago.hechizos(Caracteristicas(10, 10, 10)) shouldBe Set.empty
    }
  }

  "criterios de agrado" - {

    "Introvertido se agrada con grupos de 3 o menos héroes" in {
      val grupoPequeño = Grupo(
        List.fill(3)(Heroe(Caracteristicas(1, 1, 1), 10, Guerrero, Introvertido, heroico)),
        List.empty, List.empty, List.empty)
      Introvertido(grupoPequeño) shouldBe true

      val grupoGrande = Grupo(
        List.fill(4)(Heroe(Caracteristicas(1, 1, 1), 10, Guerrero, Introvertido, heroico)),
        List.empty, List.empty, List.empty)
      Introvertido(grupoGrande) shouldBe false
    }

    "Bigote no se agrada si hay un Ladrón en el grupo" in {
      val grupoSinLadron = Grupo(
        List(Heroe(Caracteristicas(1, 1, 1), 10, Guerrero, Introvertido, heroico)),
        List.empty, List.empty, List.empty)
      Bigote(grupoSinLadron) shouldBe true

      val grupoConLadron = Grupo(
        List(Heroe(Caracteristicas(1, 1, 1), 10, Ladron(5), Introvertido, heroico)),
        List.empty, List.empty, List.empty)
      Bigote(grupoConLadron) shouldBe false
    }

    "Interesado se agrada si el item está en el cofre común" in {
      val grupoConItem = Grupo(List(Heroe(Caracteristicas(1, 1, 1), 10, Ladron(5), Introvertido, heroico)), List(llave), List.empty, List.empty)
      val grupoSinItem = Grupo(List(Heroe(Caracteristicas(1, 1, 1), 10, Ladron(5), Introvertido, heroico)), List(ganzuas), List.empty, List.empty)

      Interesado(llave)(grupoConItem) shouldBe true
      Interesado(llave)(grupoSinItem) shouldBe false
    }

    "Loquito nunca se agrada" in {
      val grupo = Grupo(List(Heroe(Caracteristicas(1, 1, 1), 10, Ladron(5), Introvertido, heroico)), List(llave), List.empty, List.empty)
      Loquito(grupo) shouldBe false
    }
  }
}
