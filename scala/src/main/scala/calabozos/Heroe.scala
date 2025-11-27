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
  // Esto permite manejar la instanciación de un héroe muerto con un error

  // No tiene sentido que TODOS los heroes conozcan los métodos de todos los trabajos
  def fuerza(): Int =
    trabajo match {
      case trabajo: TieneFuerzaParticular => trabajo.fuerza(caracteristicas)
      case _ => caracteristicas.fuerza
    }
  
  // Fuera del contexto de saber si ya es un ladrón no tiene mucho sentido -> Podríamos sacarlo de héroe y usarlo donde se necesite
  // Investigar definir un objeto que tenga su propia lógica de matcheo (unapply)
  def habilidadManos(): Option[Int] =
    trabajo match {
      case trabajo: TieneHabilidadManos => trabajo.habilidadManos(caracteristicas)
      case _ => None
    }

  def hechizos(): Set[Hechizo] =
    trabajo match {
      case trabajo: TieneHechizos => trabajo.hechizos(caracteristicas)
      case _ => Set.empty
    }

  def leAgrada(grupo: Grupo): Boolean = criterioAgrado(grupo)

  def recibirDanio(danio: Int): Try[Heroe] =
    Try.apply(copy(salud = salud - danio))

  def sobreviveA(danio: Int): Boolean = salud - danio > 0
  
  def subirNivel(cant: Int): Heroe =
    copy(caracteristicas = caracteristicas.copy(nivel = caracteristicas.nivel + cant))
}

// ------------------------------------------- TRABAJOS -------------------------------------------
// El manejo de trabajos de esta manera evita que los trabajos conozcan los métodos particulares.
// Además si agrego un trabajo es como una operación nueva, solo tengo que agregar la implementación, no modificar anteriores

trait Trabajo

trait TieneHabilidadManos {
  def habilidadManos(c: Caracteristicas): Option[Int]
}

trait TieneFuerzaParticular {
  def fuerza(caracteristicas: Caracteristicas): Int
}

trait TieneHechizos {
  def hechizos(c: Caracteristicas): Set[Hechizo]
}

case object Guerrero extends Trabajo with TieneFuerzaParticular {
  override def fuerza(c: Caracteristicas): Int =
    (c.fuerza * (1 + 0.2 * c.nivel)).toInt
}

case class Ladron(habilidadManosBase: Int) extends Trabajo with TieneHabilidadManos {
  def habilidadManos(c: Caracteristicas): Option[Int] =
    Some(habilidadManosBase + 3 * c.nivel)
}

case class Mago(hechizos: Map[Int, Hechizo]) extends Trabajo with TieneHechizos {
  def hechizos(c: Caracteristicas): Set[Hechizo] =
    hechizos.collect { case (lvl, h) if c.nivel >= lvl => h }.toSet
}

// ------------------------------------------- HECHIZOS -------------------------------------------

trait Hechizo
case object vislumbrar extends Hechizo

// ------------------------------------------- CRITERIOS AGRADO -------------------------------------------
type CriterioAgrado = Grupo => Boolean

val Introvertido: CriterioAgrado = grupo => grupo.heroes.length <= 3
val Bigote: CriterioAgrado = grupo => !tieneLadron(grupo)
val Loquito: CriterioAgrado = grupo => false
def Interesado(item: Item): CriterioAgrado = grupo => grupo.tieneItem(item)

//trait CriterioAgrado {
//  def leAgrada(grupo: Grupo): Boolean
//}
//
//case object Introvertido extends CriterioAgrado {
//  override def leAgrada(grupo: Grupo): Boolean =
//    grupo.heroes.length <= 3
//}
//
//
//case object Bigote extends CriterioAgrado {
//  override def leAgrada(grupo: Grupo): Boolean = !grupo.tieneLadron
//}
//
//case class Interesado(item: Item) extends CriterioAgrado {
//  override def leAgrada(grupo: Grupo): Boolean = grupo.tieneItem(item)
//}
//// posibilidad cambiar por funciones
//def interesado(item:Item) (grupo:Grupo) :Boolean = grupo.tieneItem(item)
//
//case object Loquito extends CriterioAgrado {
//  override def leAgrada(grupo: Grupo): Boolean = false
//}


// ------------------------------------------- CRITERIOS DE DECISION -------------------------------------------

trait CriterioDecision
case object heroico extends CriterioDecision
case object ordenado extends CriterioDecision
case object vidente extends CriterioDecision
