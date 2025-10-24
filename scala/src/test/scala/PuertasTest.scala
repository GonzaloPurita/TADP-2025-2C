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

    //ELIGIENDO LA SIGUIENTE PUERTA TEST:
    "Los heroicos abren la primera puerte" in {
      val puerta1 = Puerta(null,List(PuertaCerrada))
      val puerta2 = Puerta(null, List(PuertaCerrada))
      val heroeHeroico = Heroe(Caracteristicas(10, 10, 0), 100, Guerrero, Introvertido, heroico)
      val grupoConHeroico = Grupo(List(heroeHeroico), List.empty, List.empty,List(puerta1,puerta2))

      val puertaASerAbierta = grupoConHeroico.decidirPuerta()

      puertaASerAbierta == puerta1
    }

    "Los ordenados priorizan puertas anteriores" in {
      val puerta1 = Puerta(null, List(PuertaCerrada))
      val puerta2 = Puerta(null, List(PuertaCerrada))
      val heroeOrdenado = Heroe(Caracteristicas(10, 10, 0), 100, Guerrero, Introvertido, ordenado)
      val grupoConOrdenado = Grupo(List(heroeOrdenado), List.empty, List.empty, List(puerta1, puerta2))

      val puertaASerAbierta = grupoConOrdenado.decidirPuerta()

      puertaASerAbierta shouldBe puerta1
    }

    "los videntes prefieren puertas de mejor resultado" in {
      val puertaTesoro = Puerta(null , List(PuertaCerrada))
      val puertaDardos = Puerta( null, List(PuertaCerrada))

      val heroe1 = Heroe(Caracteristicas(8, 12, 2), 80, Ladron(5), Introvertido, vidente)
      val grupo = Grupo(List(heroe1), List.empty, List.empty, List(puertaDardos, puertaTesoro))

      val puertaASerAbierta = grupo.decidirPuerta()

      puertaASerAbierta shouldBe puertaTesoro
    }
  }
}
