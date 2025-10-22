package calabozos

case class Habitacion(situacion: Situacion, puertas: List[Puerta]) {
  def enfrentarSituacion(grupo: Grupo): Grupo = situacion.apply(grupo)
}


trait Situacion {
  def apply(grupo: Grupo): Grupo
}

case object Nada extends Situacion {
  override def apply(grupo: Grupo): Grupo = grupo
}

case class Tesoro(item: Item) extends Situacion {
  override def apply(grupo: Grupo): Grupo =
    grupo.copy(cofreComun = grupo.cofreComun.appended(item))
}

case object Dardos extends Situacion {
  override def apply(grupo: Grupo): Grupo =
    grupo.recibirDanio(10)
}

case object TrampaLeones extends Situacion {
  override def apply(grupo: Grupo): Grupo = {
    val heroesRestantes = grupo.heroes.minByOption(_.caracteristicas.velocidad) match {
      case Some(lento) => grupo.heroes.filterNot(_ == lento)
      case None        => grupo.heroes
    }
    grupo.copy(heroes = heroesRestantes)
  }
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
      .getOrElse(grupo.recibirDanioEquitativamente(heroe.fuerzaReal))
  }
}
