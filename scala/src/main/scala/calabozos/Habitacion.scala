package calabozos

import scala.util.{Failure, Success, Try}

case class Habitacion(situacion: Situacion, puertas: List[Puerta])

def recorrerHabitacion(grupo: Grupo, habitacion: Habitacion): Grupo = {
  habitacion.situacion(grupo) match {
    // Manejar de forma monádica, no pattern matching
    case Success(grupoActualizado) =>
      val grupoConPuertas = grupoActualizado.agregarPuertasPendientes(habitacion.puertas)
      val puertaElegida = grupoConPuertas.decidirPuerta()
      puertaElegida.abrir(grupoConPuertas)
      // No printear, mapear el try a otro estado o bien manejar el Failure más arriba. No perder información.
    case Failure(error) =>
      println(s"El grupo no sobrevivió a la habitación: $error")
      grupo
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
    
/* 
  trait Situacion {
    def enfrentar(grupo: Grupo): Grupo
  }
  
  case object NoPasaNada extends Situacion {
    override def enfrentar(grupo: Grupo): Grupo = grupo
  }
  
  case class Tesoro(item: Item) extends Situacion {
    override def enfrentar(grupo: Grupo): Grupo =
      grupo.agregarItem(item)
  }
  
  case object MuchosMuchosDardos extends Situacion {
    override def enfrentar(grupo: Grupo): Grupo = grupo.recibirDanio(10)
  }
  
  /*
  case object TrampaDeLeones extends Situacion {
    override def enfrentar(grupo: Grupo): Grupo = 
      grupo.matarAlMasLento()
  }
  */
  
  case object TrampaLeones extends Situacion {
    override def enfrentar(grupo: Grupo): Grupo = {
      val heroesRestantes = grupo.heroes.minByOption(_.caracteristicas.velocidad) match {
        case Some(heroeLento) => grupo.heroes.filterNot(_ == heroeLento)
        case None             => grupo.heroes
      }
      grupo.copy(heroes = heroesRestantes)
    }
  }
  
  case class Encuentro(heroe: Heroe) extends Situacion {
    override def enfrentar(grupo: Grupo): Grupo = {
      if(seAgradan(grupo)) grupo.copy(heroes = grupo.heroes :+ heroe) else peleaAMuerte(grupo)
    }
  
    private def seAgradan(grupo: Grupo): Boolean = {
      grupo.lider().leAgrada(grupo.copy(heroes = grupo.heroes :+ heroe))
        &&
        heroe.leAgrada(grupo)
    }
    private def peleaAMuerte(grupo: Grupo): Grupo =
      if(grupo.heroes.map(_.fuerza()).sum > heroe.fuerza()) grupo.subirNivel()
      else grupo.recibirDanio(heroe.fuerza() / grupo.heroes.length)
  }
    */