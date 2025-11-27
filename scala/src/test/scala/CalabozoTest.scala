package calabozos

import org.scalatest.freespec.AnyFreeSpec
import org.scalatest.matchers.should.Matchers.*
import scala.util.{Failure, Success, Try}

class CalabozoTest extends AnyFreeSpec {

  // --- Setup de Héroes y Grupos ---
  val heroe1 = Heroe(Caracteristicas(10, 10, 5), 100, Guerrero, Introvertido, heroico)
  val heroe2 = Heroe(Caracteristicas(8, 8, 3), 80, Ladron(5), Introvertido, heroico)
  val grupoBase = Grupo(List(heroe1, heroe2), List(llave), List.empty, List.empty)
  val grupoExitoso: Grupo = grupoBase.agregarItem(ganzuas)

  // --- Setup de Puertas y Calabozos Mock ---
  val puertaExitosa: Puerta = new Puerta(null, List.empty) {
    override def abrir(g: Grupo): Try[Grupo] = Success(grupoExitoso)
  }

  val puertaQueFalla: Puerta = new Puerta(null, List.empty) {
    override def abrir(g: Grupo): Try[Grupo] = Failure(new ElGrupoNoPuedeAbrirLaPuerta(this))
  }

  val calabozoFacil = Calabozo(puertaExitosa)
  val calabozoDificil = Calabozo(puertaQueFalla)


  "Funciones de Calabozo" - {

    "recorrerCalabozo" - {
      "debería ser exitoso si la puerta principal se abre" in {
        recorrerCalabozo(grupoBase, calabozoFacil) shouldBe Success(grupoExitoso)
      }

      "debería fallar si la puerta principal no se abre" in {
        val resultado = recorrerCalabozo(grupoBase, calabozoDificil)
        resultado.isFailure shouldBe true
        resultado.failed.get shouldBe a[ElGrupoNoPuedeAbrirLaPuerta]
      }
    }

    "puntajeDeGrupo" - {
      "debería dar 0 si el recorrido falla" in {
        val resultadoFallo = Failure(new RuntimeException("Test fail"))
        puntajeDeGrupo(grupoBase, resultadoFallo) shouldBe 0
      }

      "debería calcular el puntaje correctamente en éxito (sin muertes)" in {
        // grupoAntes: 2 heroes, 1 item (llave), max nivel 5
        // Puntaje = (2 * 10) - ( (2-2) * 5 ) + 1 (cofreAntes) + 5 (maxNivelAntes)
        // Puntaje = 20 - 0 + 1 + 5 = 26
        puntajeDeGrupo(grupoBase, Success(grupoExitoso)) shouldBe 26
      }

      "debería calcular el puntaje correctamente en éxito (con 1 muerte)" in {
        val grupoConMuerte = Success(Grupo(List(heroe1), List(llave), List.empty, List.empty))
        // grupoAntes: 2 heroes, 1 item (llave), max nivel 5
        // grupoDesp: 1 heroe
        // Puntaje = (2 * 10) - ( (2-1) * 5 ) + 1 (cofreAntes) + 5 (maxNivelAntes)
        // Puntaje = 20 - 5 + 1 + 5 = 21
        puntajeDeGrupo(grupoBase, grupoConMuerte) shouldBe 21
      }
    }

    "elMejorGrupo" - {
      "debería elegir el grupo con el mayor puntaje" in {
        // Grupo Pro: 1 heroe, 3 items, max nivel 10
        val heroePro = Heroe(Caracteristicas(10, 10, 10), 100, Guerrero, Introvertido, heroico)
        val grupoPro = Grupo(List(heroePro, heroePro), List(llave, ganzuas, ganzuas), List.empty, List.empty)

        // Calabozo que mata 1 heroe (para diferenciar puntajes)
        val puertaMortal = new Puerta(null, List.empty) {
          override def abrir(g: Grupo): Try[Grupo] = Success(g.copy(heroes = g.heroes.drop(1)))
        }
        val calabozoMortal = Calabozo(puertaMortal)

        // Puntaje grupoBase: (2*10) - ((2-1)*5) + 1 + 5 = 20 - 5 + 1 + 5 = 21
        // Puntaje grupoPro:  (1*10) - ((1-0)*5) + 3 + 10 = 10 - 5 + 3 + 10 = 18
        val grupos = List(grupoPro, grupoBase)
        elMejorGrupo(grupos, calabozoMortal) shouldBe grupoPro
      }

      "debería manejar grupos que fallan el calabozo (puntaje 0)" in {
        val grupoDebil = Grupo(List(heroe2), List.empty, List.empty, List.empty)

        // Puerta que falla solo para el grupo debil
        val puertaSelectiva = new Puerta(null, List.empty) {
          override def abrir(g: Grupo): Try[Grupo] = {
            if (g.heroes.contains(heroe2) && g.heroes.length == 1)
              Failure(new ElGrupoNoPuedeAbrirLaPuerta(this))
            else
              Success(g)
          }
        }
        val calabozoSelectivo = Calabozo(puertaSelectiva)

        // Puntaje grupoBase (éxito): 26
        // Puntaje grupoDebil (falla): 0
        val grupos = List(grupoDebil, grupoBase)
        elMejorGrupo(grupos, calabozoSelectivo) shouldBe grupoBase
      }
    }

    "nivelesASubirParaSuperar" - {
      "debería devolver Some(0) si el grupo ya puede superar el calabozo" in {
        nivelesASubirParaSuperar(grupoBase, calabozoFacil) shouldBe Some(0)
      }

      "debería devolver Some(N) con los niveles necesarios para superar" in {
        val heroeNivel1 = Heroe(Caracteristicas(10, 10, 1), 100, Guerrero, Introvertido, heroico)
        val grupoNivel1 = Grupo(List(heroeNivel1), List.empty, List.empty, List.empty)

        // Puerta que solo se abre si el lider tiene nivel 3 o mas
        val puertaNivel3 = new Puerta(null, List.empty) {
          override def abrir(g: Grupo): Try[Grupo] = {
            if (g.lider().caracteristicas.nivel >= 3)
              Success(g)
            else
              Failure(new ElGrupoNoPuedeAbrirLaPuerta(this))
          }
        }
        val calabozoNivel3 = Calabozo(puertaNivel3)

        // Intento 0: Nivel 1 -> Falla
        // Intento 1: Nivel 2 -> Falla
        // Intento 2: Nivel 3 -> Exito
        nivelesASubirParaSuperar(grupoNivel1, calabozoNivel3) shouldBe Some(2)
      }

      "debería devolver None si se superan los 20 intentos" in {
        nivelesASubirParaSuperar(grupoBase, calabozoDificil) shouldBe None
      }
    }
  }
}