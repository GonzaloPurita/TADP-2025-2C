package calabozos

case class Habitacion(situacion: Situacion, puertas: List[Puerta]) {
  def enfrentarSituacion(grupo: Grupo): Grupo = situacion.apply(grupo)
}


trait Situacion {
  def apply(grupo: Grupo): Grupo
}

case class Encuentro(heroe: Heroe) extends Situacion {
  def apply(grupo: Grupo): Grupo = {
    val grupoConHeroe = grupo.copy(heroes = grupo.heroes :+ heroe)
    if (seAgradan(grupo, grupoConHeroe)) grupoConHeroe else peleaAMuerte(grupo)
  }

  private def seAgradan(original: Grupo, conHeroe: Grupo): Boolean =
    heroe.leAgrada(original) &&
      original.lider.forall(_.leAgrada(conHeroe))

  private def peleaAMuerte(grupo: Grupo): Grupo = {
    Option.when(grupo.heroes.map(_.fuerzaReal).sum > heroe.fuerzaReal) (grupo.subirNivel)
      .getOrElse(grupo.recibirDanio(heroe.fuerzaReal))
  }
}
