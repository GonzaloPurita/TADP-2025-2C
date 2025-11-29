class Habitacion(
    puertas: List[Puerta],
    situacion: Situacion
)

type Situacion = Grupo => Try[Grupo]

val NoPasaNada: Situacion = grupo => Success(grupo)
def Tesoro(item: Item): Situacion = grupo => Success(grupo.agregarItem(item))
val MuchosMuchosDardos: Situacion = grupo => grupo.recibirDanio(10)
val TrampaLeones: Situacion = grupo => Try {
  grupo.copy(heroes = grupo.integrantes.filterNot(_ == grupo.integrantes.minBy(_.caracteristicas.velocidad)))
}
def Encuentro(heroe: Heroe): Situacion = grupo => 
  if (grupo.lider().leAgrada(grupo.copy(heroes = grupo.integrantes :+ heroe)) && heroe.leAgrada(grupo))
    Success(grupo.copy(heroes = grupo.integrantes :+ heroe))
  else if (grupo.integrantes.map(_.trabajo.fuerza(grupo.lider().caracteristicas)).sum > heroe.trabajo.fuerza(heroe.caracteristicas))
    Success(grupo.subirNivel())
  else
    grupo.recibirDanio(heroe.trabajo.fuerza(heroe.caracteristicas) / grupo.integrantes.length)