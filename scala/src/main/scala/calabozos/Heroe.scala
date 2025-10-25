package calabozos

import scala.util.Try

// ------------------------------------------- CARACTERÍSTICAS -------------------------------------------

case class Caracteristicas(
    fuerza: Int,
    velocidad: Int,
    nivel: Int
)

// ------------------------------------------- HEROE -------------------------------------------

case class Heroe(
    caracteristicas: Caracteristicas,
    salud: Int,
    trabajo: Trabajo,
    criterioAgrado: CriterioAgrado,
    criterioDecision: CriterioDecision
) {
  require(salud > 0, "murio")
  // def estaMuerto(): Boolean = salud <= 0 no contemplamos heroes muertos
  
  def fuerza(): Int = trabajo.fuerza(caracteristicas)

  def habilidadManos(): Option[Int] =
    trabajo.habilidadManos(caracteristicas)

  def hechizos(): Set[Hechizo] = trabajo.hechizos(caracteristicas)

  def leAgrada(grupo: Grupo): Boolean = criterioAgrado.leAgrada(grupo)

  def recibirDanio(danio: Int): Option[Heroe] =
    if(sobreviveA(danio)) Option.apply(copy(salud= salud - danio)) else None
  // cambiar x esto
  def recibirDanio2(danio: Int): Try[Heroe] =
    Try.apply(copy(salud= salud - danio))

  def sobreviveA(danio: Int): Boolean = salud - danio > 0
  
  def subirNivel(cant: Int): Heroe =
    copy(caracteristicas = caracteristicas.copy(nivel = caracteristicas.nivel + cant))
}

// ------------------------------------------- TRABAJOS -------------------------------------------

trait Trabajo {
  def fuerza(caracteristicas: Caracteristicas): Int = caracteristicas.fuerza
  def habilidadManos(caracteristicas: Caracteristicas): Option[Int] = None
  def hechizos(c: Caracteristicas): Set[Hechizo] = Set.empty
}

case object Guerrero extends Trabajo {
  override def fuerza(c: Caracteristicas): Int =
    (c.fuerza * (1 + 0.2 * c.nivel)).toInt
}

case class Ladron(habilidadManosBase: Int) extends Trabajo {
  override def habilidadManos(c: Caracteristicas): Option[Int] =
    Some(habilidadManosBase + 3 * c.nivel)
}

case class Mago(hechizos: Map[Int, Hechizo]) extends Trabajo {
  override def hechizos(c: Caracteristicas): Set[Hechizo] =
    hechizos.collect { case (lvl, h) if c.nivel >= lvl => h }.toSet
}

// ------------------------------------------- HECHIZOS -------------------------------------------

trait Hechizo
case object vislumbrar extends Hechizo

// ------------------------------------------- CRITERIOS AGRADO -------------------------------------------


trait CriterioAgrado {
  def leAgrada(grupo: Grupo): Boolean
}

case object Introvertido extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean =
    grupo.heroes.length <= 3
}


case object Bigote extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean = !grupo.tieneLadron
}

case class Interesado(item: Item) extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean = grupo.tieneItem(item)
}
// posibilidad cambiar por funciones
def interesado(item:Item) (grupo:Grupo) :Boolean = grupo.tieneItem(item)

case object Loquito extends CriterioAgrado {
  override def leAgrada(grupo: Grupo): Boolean = false
}

// ------------------------------------------- CRITERIOS DE DECISION -------------------------------------------

trait CriterioDecision
case object heroico extends CriterioDecision
case object ordenado extends CriterioDecision
case object vidente extends CriterioDecision
