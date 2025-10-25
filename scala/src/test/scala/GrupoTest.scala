package calabozos

import org.scalatest.freespec.AnyFreeSpec
import org.scalatest.matchers.should.Matchers.*

class GrupoTest extends AnyFreeSpec {
  "métodos de Grupo" - {
    val heroe1 = Heroe(Caracteristicas(10, 10, 1), 100, Guerrero, Introvertido, heroico)
    val heroe2 = Heroe(Caracteristicas(8, 8, 2), 80, Ladron(5), Bigote, ordenado)
    val grupoBase = Grupo(List(heroe1, heroe2), List(llave), List.empty, List.empty)

    "tieneItem devuelve true si el ítem está en el cofre común" in {
      grupoBase.tieneItem(llave) shouldBe true
      grupoBase.tieneItem(ganzuas) shouldBe false
    }

    "tieneLadron devuelve true si hay un Ladrón en el grupo" in {
      grupoBase.tieneLadron shouldBe true
    }

    "tieneMagoCon devuelve false si no hay magos en el grupo" in {
      grupoBase.tieneMagoCon(vislumbrar) shouldBe false
    }

    "agregarItem añade un ítem al cofre común" in {
      val grupoNuevo = grupoBase.agregarItem(ganzuas)
      grupoNuevo.cofreComun should contain(ganzuas)
      grupoNuevo.cofreComun.size shouldBe (grupoBase.cofreComun.size + 1)
    }

    "subirNivel incrementa el nivel de todos los héroes" in {
      val grupoSubido = grupoBase.subirNivel()

      grupoSubido.heroes
        .zip(grupoBase.heroes)
        .foreach { case (nuevo, original) =>
          nuevo.caracteristicas.nivel shouldBe original.caracteristicas.nivel + 1
        }
    }


    "recibirDanio elimina héroes muertos" in {
      val grupoDaniado = grupoBase.recibirDanio(80)
      grupoDaniado.heroes.size should be < grupoBase.heroes.size
    }

    "al morir el lider el rol de lider queda en manos del siguiente" in {
      val danio = 70
      val heroe1 = Heroe(Caracteristicas(10, 10, 1), 70, Guerrero, Introvertido, heroico)
      val heroe2 = Heroe(Caracteristicas(8, 8, 2), 100, Ladron(5), Bigote, ordenado)
      val heroe3 = Heroe(Caracteristicas(8, 8, 2), 90, Ladron(5), Introvertido, ordenado)
      val grupoConLider1 = Grupo(List(heroe1, heroe2, heroe3), List(llave), List.empty, List.empty)

      val liderAntesDanio = grupoConLider1.lider()
      val grupoConLider2 = grupoConLider1.recibirDanio(danio)
      val liderDespuesDanio = grupoConLider2.lider()

      liderDespuesDanio shouldBe heroe2.copy(salud = heroe2.salud - danio)
    }
    
    "al morir todos los heroes de un grupo falla" in {
      true shouldBe false
    }
  }
}
