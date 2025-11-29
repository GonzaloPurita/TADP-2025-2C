package calabozos

import scala.util.{Failure, Success, Try}

case class CalabozoSinSalidaException(grupo: Grupo)
  extends RuntimeException("El calabozo no tiene salida: " + grupo)

case class Habitacion(situacion: Situacion, puertas: List[Puerta])

def recorrerHabitacion(grupo: Grupo, habitacion: Habitacion): Try[Grupo] = {
  habitacion.situacion(grupo)
    .map(_.agregarPuertasPendientes(habitacion.puertas))
    .flatMap { grupoConPuertas =>
      grupoConPuertas.decidirPuerta()
        .map(p => p.abrir(grupoConPuertas))                         
        .getOrElse(Failure(CalabozoSinSalidaException(grupo)))
    }
}

type Situacion = Grupo => Try[Grupo]

val NoPasaNada: Situacion = grupo => Success(grupo)
def Tesoro(item: Item): Situacion = grupo => Success(grupo.agregarItem(item))
val MuchosMuchosDardos: Situacion = grupo => grupo.recibirDanio(10)
val TrampaLeones: Situacion = grupo => Try {
  grupo.copy(heroes = grupo.heroes.filterNot(_ == grupo.heroes.minBy(_.caracteristicas.velocidad)))
}
def Encuentro(heroe: Heroe): Situacion = grupo => 
  if (grupo.lider().leAgrada(grupo.copy(heroes = grupo.heroes :+ heroe)) && heroe.leAgrada(grupo))
    Success(grupo.copy(heroes = grupo.heroes :+ heroe))
  else if (grupo.heroes.map(_.fuerza()).sum > heroe.fuerza())
    Success(grupo.subirNivel())
  else
    grupo.recibirDanio(heroe.fuerza() / grupo.heroes.length)



