package calabozos

import scala.util.Try

case class Calabozo(puertaPrincipal: Puerta)

class ElGrupoNoPuedeAbrirLaPuerta(puerta: Puerta) 
  extends RuntimeException("El grupo no pudo habrir la puerta: " + puerta)

// en calabozo
def recorrerCalabozo(grupo: Grupo, calabozo: Calabozo): Try[Grupo] = {
  Try.apply(
    recorrerPuerta(grupo.agregarPuertaPendiente(calabozo.puertaPrincipal), 
                      calabozo.puertaPrincipal)
  )
}

// abrirPuerta en puerta
def recorrerPuerta(grupo: Grupo, puerta: Puerta): Grupo = {
  puerta match {
    case salida => grupo
    case p if p.puedeSerAbiertaPor(grupo) => 
      recorrerHabitacion(grupo.agregarPuertaRecorrida(puerta), puerta.habitacion)
    case _ => throw new ElGrupoNoPuedeAbrirLaPuerta(puerta)
  }
}

// en habitacion
def recorrerHabitacion(grupo: Grupo, habitacion: Habitacion): Grupo = {
  val grupoNuevo = habitacion.situacion.
    enfrentar(grupo).agregarPuertasPendientes(habitacion.puertas)
  recorrerPuerta(grupoNuevo, grupoNuevo.decidirPuerta())
}
