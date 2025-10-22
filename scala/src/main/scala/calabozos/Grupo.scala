package calabozos

import scala.math.Ordered.orderingToOrdered
import scala.util.Try

case class Grupo(heroes: List[Heroe], cofreComun: List[Item],
                 puertasRecorridas: List[Puerta], puertasNoRecorridas: List[Puerta]) {

  def lider(): Option[Heroe] = heroes.headOption

  def recibirDanio(danio: Int): Grupo =
    this.copy(heroes = heroes.flatMap(_.recibirDanio(danio)))

  def tieneLadronDeHabilidad(nivel: Int): Boolean =
    heroes.exists(_.habilidadManos().exists(_ >= nivel))

  def tieneItem(item: Item): Boolean = cofreComun.contains(item)
  def tieneLadron: Boolean = heroes.exists(_.trabajo.isInstanceOf[Ladron])

  def tieneMagoCon(hechizo: Hechizo): Boolean =
    heroes.exists(_.hechizos().contains(hechizo))

  def agregarItem(item: Item): Grupo =
    copy(cofreComun = cofreComun.appended(item))

  def subirNivel(): Grupo =
    copy(heroes = heroes.map(_.subirNivel(1)))

  def recorrerCalabozo(calabozo: Calabozo): Try[Grupo] =
    abrirPuerta(calabozo.puertaPrincipal)

  private def abrirPuerta(puerta: Puerta): Try[Grupo] = {
    if (puerta.puedeSerAbiertaPor(this)) {
      agregarPuertaRecorrida(puerta)
        .recorrerHabitacion(puerta.habitacion)
    } else throw ElGrupoNoPuedeAbrirLaPuerta
  }

  private def agregarPuertaRecorrida(puerta: Puerta): Grupo =
    copy(puertasRecorridas = puertasRecorridas :+ puerta,
      puertasNoRecorridas = puertasNoRecorridas.filterNot(_.equals(puerta)))
      
  private def agregarPuertasNoRecorridas(puertas: List[Puerta]): Grupo = {
    copy(puertasNoRecorridas = puertasNoRecorridas.appendedAll(puertas))
  }

  private def recorrerHabitacion(habitacion: Habitacion): Try[Grupo] = {
    val nuevoGrupo = habitacion.situacion.enfrentar(this)
      .agregarPuertasNoRecorridas(habitacion.puertas)
    
    nuevoGrupo.abrirPuerta(nuevoGrupo.decidirPuerta())
  }
  
  private def decidirPuerta(habitacion: Habitacion): Puerta = {
     lider().get.criterioDecision match {
       case heroico => puertasNoRecorridas.head
       case ordenado => puertasNoRecorridas.diff(habitacion.puertas).head
       case vidente =>
         puertasNoRecorridas
           .flatMap { p =>
             Try(soloSiguientePuerta(p)).toOption.map(grupo => (p, grupo))
           }
           .maxBy { case (_, grupo) =>
             grupo.cantidadVivos() * 10 - grupo.cantidadMuertos() * 5 + grupo.cantidadItems() + grupo.nivelMasAlto
           }
           ._1
     }

  }

  // cantidad de héroes vivos * 10 - cantidad de héroes muertos * 5 + cantidad de objetos en el cofre + el nivel más alto del grupo
  
  
  private def soloSiguientePuerta(puerta: Puerta): Grupo = {
    if (puerta.puedeSerAbiertaPor(this)) {
      puerta.habitacion.situacion.enfrentar(agregarPuertaRecorrida(puerta))
    } else throw ElGrupoNoPuedeAbrirLaPuerta
  }
}


class GrupoMuertoException(habitacion: Habitacion)
    extends RuntimeException("El grupo murio en la habitacion: " + habitacion)

object ElGrupoNoPuedeAbrirLaPuerta extends RuntimeException

trait Item
case object llave extends Item
case object ganzuas extends Item




