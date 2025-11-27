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

  def fuerza(): Int = trabajo.fuerza(caracteristicas)
  def habilidadManos(): Option[Int] = trabajo.habilidadManos(caracteristicas)
  def hechizos(): Set[Hechizo] = trabajo.hechizos(caracteristicas)

  def leAgrada(grupo: Grupo): Boolean = criterioAgrado(grupo)

  def recibirDanio(danio: Int): Try[Heroe] =
    Try.apply(copy(salud = salud - danio))

  def sobreviveA(danio: Int): Boolean = salud - danio > 0

  def subirNivel(cant: Int): Heroe =
    copy(caracteristicas = caracteristicas.copy(nivel = caracteristicas.nivel + cant))
}

// ------------------------------------------- TRABAJOS -------------------------------------------
trait Trabajo {
  def fuerza(caracteristicas: Caracteristicas): Int = caracteristicas.fuerza
  def habilidadManos(caracteristicas: Caracteristicas): Option[Int] = None
  def hechizos(caracteristicas: Caracteristicas): Set[Hechizo] = Set.empty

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
type CriterioAgrado = Grupo => Boolean

val Introvertido: CriterioAgrado = grupo => grupo.heroes.length <= 3
val Bigote: CriterioAgrado = grupo => !tieneLadron(grupo)
val Loquito: CriterioAgrado = grupo => false
def Interesado(item: Item): CriterioAgrado = grupo => grupo.tieneItem(item)

// ------------------------------------------- CRITERIOS DE DECISION -------------------------------------------

trait CriterioDecision
case object heroico extends CriterioDecision
case object ordenado extends CriterioDecision
case object vidente extends CriterioDecision
