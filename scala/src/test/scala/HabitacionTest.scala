package calabozos

import org.scalatest.freespec.AnyFreeSpec
import org.scalatest.matchers.should.Matchers.*

class HabitacionTest extends AnyFreeSpec {
  "Habitaciones y situaciones" - {
    val heroe1 = Heroe(Caracteristicas(10, 15, 1), 100, Guerrero, Bigote, heroico)
    val heroe2 = Heroe(Caracteristicas(8, 12, 2), 80, Ladron(5), Introvertido, ordenado)
    val heroeEncontrado = Heroe(Caracteristicas(10, 15, 1), 100, Ladron(13), Bigote, heroico)
    val heroeEncontrado1 = Heroe(Caracteristicas(20, 15, 1), 100, Ladron(13), Bigote, heroico)
    val grupoBase = Grupo(List(heroe1, heroe2), List(llave), List.empty, List.empty)
    val habitacionEncuentro = Habitacion(Encuentro(heroeEncontrado), List.empty)
    val habitacionEncuentro1 = Habitacion(Encuentro(heroeEncontrado1), List.empty)


      "Si la habitacion tiene un tesoro perdido el grupo añade el item al cofre" in {
      val habitacionConTesoro = Habitacion(Tesoro(llave), List.empty)

      val heroe1 = Heroe(Caracteristicas(10, 10, 1), 70, Guerrero, Introvertido, heroico)
      val grupo = Grupo(List(heroe1), List.empty, List.empty, List.empty)

      val grupoConItem = habitacionConTesoro.situacion.enfrentar(grupo)

      grupoConItem.tieneItem(llave) shouldBe true
    }


    "Todos los integrantes pierden 10 de salud si el cuarto dispara nube de dardos" in {
      val habitacionDardos = Habitacion(MuchosMuchosDardos, List.empty)
      val grupoDañado = habitacionDardos.situacion.enfrentar(grupoBase)

      grupoDañado.heroes.map(_.salud) shouldBe grupoBase.heroes.map(_.salud - 10)
    }

    "Si entran a una habitacion con trampa de leones el más lento muere" in {
      val habitacionLeones = Habitacion(TrampaLeones, List.empty)

      var grupoSinMasLento = habitacionLeones.situacion.enfrentar(grupoBase)
      grupoSinMasLento.heroes.contains(Heroe(Caracteristicas(8, 12, 2), 80, Ladron(5), Bigote, ordenado)) shouldBe false
    }


    "El grupo no se agrada y pierde contra el lider encontrado" in {
      val grupoPerdedor = habitacionEncuentro1.situacion.enfrentar(grupoBase)
      val dañoADescontar = heroeEncontrado1.fuerza() / grupoBase.heroes.length

      grupoPerdedor.heroes
        .zip(grupoBase.heroes)
        .foreach { case (perdedor, original) =>
          perdedor.salud shouldBe original.salud - dañoADescontar
        }
    }

    "El grupo se encuentra con un heroe, no se agrada y gana la pelea" in {
      val grupoGanador = habitacionEncuentro.situacion.enfrentar(grupoBase)

      grupoGanador.heroes
        .zip(grupoBase.heroes)
        .foreach { case (ganador, original) =>
          ganador.caracteristicas.nivel shouldBe original.caracteristicas.nivel + 1
        }
    }
  }
}