package calabozos
// poner punto de entrada en el grupo
case class Puerta(habitacion: Habitacion, dificutades: List[Dificutad]) {
  def puedeSerAbiertaPor(grupo: Grupo): Boolean =
    grupo.tieneLadronDeHabilidad(20) ||
      dificutades.forall(_.puedenSuperar(grupo))
}

object salida extends Puerta(null, List.empty)

trait Dificutad {
  def puedenSuperar(grupo: Grupo): Boolean
}

// cambiar por EstaCerrada(?
case object PuertaCerrada extends Dificutad {
  override def puedenSuperar(grupo: Grupo): Boolean =
    grupo.tieneItem(llave) ||
      grupo.tieneLadronDeHabilidad(10) ||
      (grupo.tieneLadron && grupo.tieneItem(ganzuas))
}

case object PuertaEscondida extends Dificutad{
  override def puedenSuperar(grupo: Grupo): Boolean =
    grupo.tieneMagoCon(vislumbrar) ||
      grupo.tieneLadronDeHabilidad(6)
}

case class PuertaEncantada(hechizo: Hechizo) extends Dificutad{
  override def puedenSuperar(grupo: Grupo): Boolean =
    grupo.tieneMagoCon(hechizo)
}

