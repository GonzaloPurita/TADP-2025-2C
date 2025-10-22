package calabozos

case class Heroe(caracteristicas: Caracteristicas,
            salud: Int, trabajo: Trabajo, criterioAgrado: CriterioAgrado) {
  def fuerzaReal: Int = trabajo.fuerzaReal(caracteristicas)
  def habilidadManos: Option[Int] = trabajo.habilidadManos(caracteristicas)
  def hechizosDisponibles: Set[String] = trabajo.hechizosDisponibles(caracteristicas)

  def subirDeNivel: Heroe = copy(caracteristicas =
  caracteristicas.copy(nivel = caracteristicas.nivel + 1))

  def recibirDanio(danio: Int): Option[Heroe] =  
    if(sobrevivireA(danio)) Option.apply(copy(salud = salud - danio)) else None
  
  private def sobrevivireA(danio: Int): Boolean = salud - danio > 0
  
  def leAgrada(unGrupo: Grupo): Boolean = criterioAgrado.leAgrada(unGrupo)
}

case class Caracteristicas(fuerza: Int, velocidad: Int, nivel: Int)

trait Trabajo {
  def fuerzaReal(caracteristicas: Caracteristicas): Int = caracteristicas.fuerza
  def habilidadManos(caracteristicas: Caracteristicas): Option[Int] = None
  def hechizosDisponibles(caracteristicas: Caracteristicas): Set[String] = Set.empty
}

case object Guerrero extends Trabajo {
  override def fuerzaReal(c: Caracteristicas): Int =
    (c.fuerza * (1 + 0.2 * c.nivel)).toInt
}

case class Ladron(baseHabilidadManos: Int) extends Trabajo {
  override def habilidadManos(c: Caracteristicas): Option[Int] =
    Some(baseHabilidadManos + 3 * c.nivel)
}

case class Mago(hechizos: Map[Int, String]) extends Trabajo {
  override def hechizosDisponibles(c: Caracteristicas): Set[String] =
    hechizos.collect { case (lvl, h) if c.nivel >= lvl => h }.toSet
}


trait CriterioAgrado {
  def leAgrada(grupo: Grupo): Boolean
}

case object Introvertido extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean =
    grupo.heroes.length <= 3
}

case object Bigote extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean =
    ! grupo.heroes.map(_.trabajo).exists(_.isInstanceOf[Ladron])
}

case class Interesado(item: Item) extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean =
    grupo.cofreComun.contains(item)
}

case object Loquito extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean = false
}
