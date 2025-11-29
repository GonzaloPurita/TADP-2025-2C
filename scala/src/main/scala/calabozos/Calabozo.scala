package calabozos

import scala.util.{Failure, Success, Try}

case class Calabozo(puertaPrincipal: Puerta)

def recorrerCalabozo(grupo: Grupo, calabozo: Calabozo): Try[Grupo] = {
  val puerta = calabozo.puertaPrincipal
  puerta.abrir(grupo.agregarPuertaPendiente(puerta))
}

def puntajeDeGrupo(grupoAntes: Grupo, grupoDesp: Try[Grupo]): Int = {
  grupoDesp.map { grupoActual =>
    grupoAntes.heroes.length * 10 -
    (grupoAntes.heroes.length - grupoActual.heroes.length) * 5 +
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

//def nivelesASubirParaSuperar2(grupo: Grupo, calabozo: Calabozo): Option[Int] = {
//  def f(grupo: Grupo, calabozo: Calabozo, nivelExtra: Int): Option[Int] = {
//    if (nivelExtra > 20) return None
//
//    recorrerCalabozo(grupo, calabozo)
//      .map(_ => nivelExtra) // Si es exito, nos quedamos con el nivel actual (Some(nivelExtra))
//      .toOption // Lo pasamos a un option ya que es un try
//      .getOrElse(f(grupo.subirNivel(), calabozo, nivelExtra + 1)) // En caso de que falle, intentamos con un nivel más 
//  }
//  f(grupo, calabozo, 0)
//}
