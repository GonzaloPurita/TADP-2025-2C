package calabozos

import scala.util.{Success, Try}

case class GrupoMuertoException(grupo: Grupo)
  extends RuntimeException("El grupo está muerto: " + grupo)

case class Grupo(
    heroes: List[Heroe],
    cofreComun: List[Item],
    puertasRecorridas: List[Puerta],
    puertasPendientes: List[Puerta]
  ) {
  if(heroes.isEmpty) throw GrupoMuertoException(this)

  def lider(): Heroe = heroes.head

  def recibirDanio(danio: Int): Try[Grupo] = {
    Try{
      this.copy(heroes = heroes.flatMap(_.recibirDanio(danio).toOption))
    }
  }

  def tieneItem(item: Item): Boolean = cofreComun.contains(item)

  def agregarItem(item: Item): Grupo =
    copy(cofreComun = cofreComun.appended(item))

  def subirNivel(): Grupo =
    copy(heroes = heroes.map(_.subirNivel(1)))

  def agregarPuertaPendiente(puerta: Puerta): Grupo =
    copy(puertasPendientes = puertasPendientes :+ puerta)

  def agregarPuertaRecorrida(puerta: Puerta): Grupo =
    copy(puertasPendientes = puertasPendientes.filterNot(_.eq(puerta)),
      puertasRecorridas = puertasRecorridas :+ puerta)

  def agregarPuertasPendientes(puertas: List[Puerta]): Grupo =
    puertas.foldLeft(this)((grupo, puerta) => grupo.agregarPuertaPendiente(puerta))

  def decidirPuerta(): Option[Puerta] = {
    if (puertasPendientes.isEmpty) return None
    lider().criterioDecision match {
      case heroico => Some(puertasPendientes.head)
      case ordenado => Some(puertasPendientes.find(_.puedeSerAbiertaPor(this))
        .getOrElse(puertasPendientes.head))
      case vidente => Some(puertasPendientes
        .flatMap { p =>
          Try(aplicarSituacionSiguientePuertaAlGrupo(p)).toOption.map(grupoAfectado => (p, grupoAfectado, this.heroes.length))
        }
        .maxBy { (_, grupoAfectado, vivosAlInicio) =>
          val vivosActual = grupoAfectado.heroes.length
          vivosActual * 10 - (vivosAlInicio - vivosActual) * 5
            + grupoAfectado.cofreComun.length + grupoAfectado.heroes.map(_.caracteristicas.nivel).max
        }._1)
    }
  }

  private def aplicarSituacionSiguientePuertaAlGrupo(puerta: Puerta): Grupo = {
    if (puerta.puedeSerAbiertaPor(this)) {
      puerta.habitacion.situacion(this).get
    } else throw new ElGrupoNoPuedeAbrirLaPuerta(puerta)
  }
}

trait Item
case object llave extends Item
case object ganzuas extends Item




