package calabozos

import org.scalatest.freespec.AnyFreeSpec
import org.scalatest.matchers.should.Matchers.*

class PuertasTest extends AnyFreeSpec {
  "puertas y dificultades" - {

    val ladronFuerte = Heroe(Caracteristicas(5, 5, 2), 100, Ladron(10), Introvertido, heroico)
    val ladronDebil = Heroe(Caracteristicas(5, 5, 2), 100, Ladron(1), Introvertido, heroico)
    val mago = Heroe(Caracteristicas(3, 3, 5), 100, Mago(Map(1 -> vislumbrar)), Introvertido, vidente)
    val grupoConLadron = Grupo(List(ladronFuerte), List.empty, List.empty, List.empty)
    val grupoConMago = Grupo(List(mago), List.empty, List.empty, List.empty)
    val grupoConLlave = Grupo(List(ladronFuerte), List(llave), List.empty, List.empty)
    val grupoConGanzua = Grupo(List(ladronDebil), List(ganzuas), List.empty, List.empty)


    "PuertaCerrada puede ser abierta por grupo con ganzuas" in {
      PuertaCerrada.puedenSuperar(grupoConGanzua) shouldBe true
    }

    "PuertaCerrada puede ser abierta por grupo con llave" in {
      PuertaCerrada.puedenSuperar(grupoConLlave) shouldBe true
    }

    "PuertaCerrada puede ser abierta por ladrón con habilidad suficiente" in {
      val grupo = Grupo(List(Heroe(Caracteristicas(1, 1, 1), 100, Ladron(7), Introvertido, heroico)), List.empty, List.empty, List.empty)
      PuertaCerrada.puedenSuperar(grupo) shouldBe true
    }

    "PuertaEscondida puede ser abierta por mago con vislumbrar" in {
      PuertaEscondida.puedenSuperar(grupoConMago) shouldBe true
    }

    "PuertaEscondida puede ser abierta por ladron de habildiad 6 o mas" in {
      PuertaEscondida.puedenSuperar(grupoConLadron) shouldBe true
    }

    "PuertaEncantada solo puede abrirse si hay un mago con el hechizo exacto" in {
      val hechizoEspecial = new Hechizo {}
      val magoConHechizo = Heroe(Caracteristicas(2, 2, 5), 100, Mago(Map(1 -> hechizoEspecial)), Introvertido, vidente)
      val grupo = Grupo(List(magoConHechizo), List.empty, List.empty, List.empty)
      val puerta = PuertaEncantada(hechizoEspecial)
      puerta.puedenSuperar(grupo) shouldBe true
    }

    "Un grupo con ladron de habilidad 20 o mas puede abrir cualquier puerta" in {
      val puerta = Puerta(null, List(PuertaCerrada, PuertaEscondida))
      puerta.puedeSerAbiertaPor(grupoConLadron) shouldBe true
    }
  }
}
