package calabozos

import scala.util.{Failure, Success, Try}

case class Calabozo(puertaPrincipal: Puerta)

class ElGrupoNoPuedeAbrirLaPuerta(puerta: Puerta) 
  extends RuntimeException("El grupo no pudo abrir la puerta: " + puerta)

def recorrerCalabozo(grupo: Grupo, calabozo: Calabozo): Try[Grupo] = {
  val puerta = calabozo.puertaPrincipal
  puerta.abrir(grupo.agregarPuertaPendiente(puerta))
}

def puntajeDeGrupo(grupoAntes: Grupo, grupoDesp: Try[Grupo]): Int = {
  grupoDesp.map { g =>
    grupoAntes.heroes.length * 10 -
    (grupoAntes.heroes.length - g.heroes.length) * 5 +
    grupoAntes.cofreComun.length +
    grupoAntes.heroes.map(_.caracteristicas.nivel).max
  }.getOrElse(0)
}

def elMejorGrupo(grupos: List[Grupo], calabozo: Calabozo): Grupo = {
  grupos.maxBy(g => puntajeDeGrupo(g, recorrerCalabozo(g, calabozo)))
}

def elMejorCalabozo(grupo: Grupo, calabozos: List[Calabozo]): Calabozo = {
  calabozos.maxBy(c => puntajeDeGrupo(grupo, recorrerCalabozo(grupo, c)))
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
