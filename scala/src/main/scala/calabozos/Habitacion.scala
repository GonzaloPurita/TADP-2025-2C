package calabozos

case class Habitacion(situacion: Situacion, puertas: List[Puerta]) {
  def enfrentar(grupo: Grupo): Grupo = {
    situacion.enfrentar(grupo) match {
      case g if g.heroes.isEmpty => throw new GrupoMuertoException(this)
      case g => g
    }
  }
}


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
    grupo.lider().forall(_.leAgrada(grupo.copy(heroes = grupo.heroes :+ heroe)))
      &&
      heroe.leAgrada(grupo)
  }
  private def peleaAMuerte(grupo: Grupo): Grupo =
    if(grupo.heroes.map(_.fuerza()).sum > heroe.fuerza()) grupo.subirNivel()
    else grupo.recibirDanio(heroe.fuerza() / grupo.heroes.length)
}

