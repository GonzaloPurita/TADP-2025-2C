package calabozos

import org.scalatest.freespec.AnyFreeSpec
import org.scalatest.matchers.should.Matchers.*

class HeroeTests extends AnyFreeSpec {
  "métodos de Heroe" - {

    "subir de nivel cambia características" in {
      val caracteristicasIniciales = Caracteristicas(10, 10, 0)
      val caracteristicasFinales = caracteristicasIniciales.copy(nivel = caracteristicasIniciales.nivel + 1)
      val heroe = Heroe(caracteristicasIniciales, 100, Guerrero, Introvertido)

      val heroeSubidoDeNivel = heroe.subirDeNivel
      heroeSubidoDeNivel.caracteristicas should not be caracteristicasIniciales
      heroeSubidoDeNivel.caracteristicas shouldBe caracteristicasFinales
    }

    "si sobrevive al daño se devuelve" in {
      val heroe = Heroe(Caracteristicas(10, 10, 0), 100, Guerrero, Introvertido)
      val danioNoMortal = 90
      val heroePresente = heroe.recibirDanio(danioNoMortal)
      heroePresente.isDefined shouldBe true
    }

    "si NO sobrevive al daño NO se devuelve" in {
      val heroe = Heroe(Caracteristicas(10, 10, 0), 100, Guerrero, Introvertido)
      val danioMortal = 110
      val heroePresente = heroe.recibirDanio(danioMortal)
      heroePresente.isDefined shouldBe false
    }
  }

  "métodos de Trabajos" - {

    "Guerrero aumenta su fuerza real con el nivel" in {
      val c = Caracteristicas(fuerza = 10, velocidad = 5, nivel = 2)
      Guerrero.fuerzaReal(c) shouldBe (10 * (1 + 0.2 * 2)).toInt // 14
    }

    "Ladrón incrementa habilidad de manos según nivel" in {
      val ladron = Ladron(baseHabilidadManos = 5)
      ladron.habilidadManos(Caracteristicas(10, 10, 3)) shouldBe Some(5 + 3 * 3) // 14
    }

    "Mago obtiene solo los hechizos que su nivel permite" in {
      val hechizos = Map(1 -> "Bola de fuego", 3 -> "Rayo", 5 -> "Meteorito")
      val mago = Mago(hechizos)
      mago.hechizosDisponibles(Caracteristicas(10, 10, 3)) shouldBe Set("Bola de fuego", "Rayo")
    }

    "Mago sin hechizos conocidos devuelve conjunto vacío" in {
      val mago = Mago(Map.empty)
      mago.hechizosDisponibles(Caracteristicas(10, 10, 10)) shouldBe Set.empty
    }
  }

  "métodos de Criterio de Agrado" - {

    "Introvertido se agrada con grupos de 3 o menos héroes" in {
      val grupoPequeño = Grupo(List.fill(3)(Heroe(Caracteristicas(1, 1, 1), 10, Guerrero, Introvertido)), List.empty)
      Introvertido.leAgrada(grupoPequeño) shouldBe true

      val grupoGrande = Grupo(List.fill(4)(Heroe(Caracteristicas(1, 1, 1), 10, Guerrero, Introvertido)), List.empty)
      Introvertido.leAgrada(grupoGrande) shouldBe false
    }

    "Bigote no se agrada si hay un Ladrón en el grupo" in {
      val grupoSinLadron = Grupo(List(Heroe(Caracteristicas(1, 1, 1), 10, Guerrero, Introvertido)), List.empty)
      Bigote.leAgrada(grupoSinLadron) shouldBe true

      val grupoConLadron = Grupo(List(Heroe(Caracteristicas(1, 1, 1), 10, Ladron(5), Introvertido)), List.empty)
      Bigote.leAgrada(grupoConLadron) shouldBe false
    }

    "Interesado se agrada si el item está en el cofre común" in {
      val item = Item("Espada")
      val grupoConItem = Grupo(Nil, List(item))
      val grupoSinItem = Grupo(Nil, List(Item("Armadura")))

      Interesado(item).leAgrada(grupoConItem) shouldBe true
      Interesado(item).leAgrada(grupoSinItem) shouldBe false
    }

    "Loquito nunca se agrada" in {
      val grupo = Grupo(Nil, List.empty)
      Loquito.leAgrada(grupo) shouldBe false
    }
  }
  

}
