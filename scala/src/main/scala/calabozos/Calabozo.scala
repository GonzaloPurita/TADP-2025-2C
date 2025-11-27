package calabozos

import scala.util.{Failure, Success, Try}

case class Calabozo(puertaPrincipal: Puerta)

class ElGrupoNoPuedeAbrirLaPuerta(puerta: Puerta) 
  extends RuntimeException("El grupo no pudo habrir la puerta: " + puerta)

// en calabozo
def recorrerCalabozo(grupo: Grupo, calabozo: Calabozo): Try[Grupo] =
  Try {
    val puerta = calabozo.puertaPrincipal
    puerta.abrir(grupo.agregarPuertaPendiente(puerta))
  }.map { g =>
    println("El grupo superó el calabozo")
    g
  }.recover { case e =>
    println("El grupo no pudo superar el calabozo")
    throw e
  }

def puntajeDeGrupo(grupoAntes: Grupo, grupoDesp: Try[Grupo]): Int = {
  grupoDesp match {
    // Manejar de forma monádica
    case Success(gDesp) =>
      grupoAntes.heroes.length * 10 -
        (grupoAntes.heroes.length - gDesp.heroes.length) * 5 +
        grupoAntes.cofreComun.length +
        grupoAntes.heroes.map(_.caracteristicas.nivel).max

    case Failure(_) =>
      0 
  }
}

def elMejorGrupo(grupos: List[Grupo], calabozo: Calabozo): Grupo = {
  grupos.maxBy(g => puntajeDeGrupo(g, recorrerCalabozo(g, calabozo)))
}

def nivelesASubirParaSuperar(grupo: Grupo, calabozo: Calabozo): Option[Int] = {
  def f: (Grupo, Calabozo, Int) => Option[Int] = (grupo, calabozo, nivelesSubidos) => {
    recorrerCalabozo(grupo, calabozo) match {
      case _ if nivelesSubidos > 20 => None
      case Success(_) => Some(nivelesSubidos)
      case Failure(_) => f(grupo.subirNivel(), calabozo, nivelesSubidos + 1)
    }
  }
  
  f(grupo, calabozo, 0)
}



// abrirPuerta en puerta


// en habitacion YA LO MOVIMOS
//def recorrerHabitacion(grupo: Grupo, habitacion: Habitacion): Grupo = {
//  val grupoNuevo = habitacion.situacion.
//    enfrentar(grupo).agregarPuertasPendientes(habitacion.puertas)
//  recorrerPuerta(grupoNuevo, grupoNuevo.decidirPuerta())
//}
