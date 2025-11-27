package calabozos
// poner punto de entrada en el grupo
case class Puerta(habitacion: Habitacion, dificultades: List[Dificultad]) {
  def puedeSerAbiertaPor(grupo: Grupo): Boolean = {
    tieneLadronDeHabilidad(20)(grupo) ||
      dificultades.forall(d => d(grupo))
  }
    // Deberia devolver try de grupo. Al trabajar de forma inmutable el resultado debería contener la informacion de si fue exitoso o no
    // No cortar el flujo de ejecución
    def abrir(grupo: Grupo): Grupo = {
      this match {
        case salida => grupo
        case p if p.puedeSerAbiertaPor(grupo) =>
          recorrerHabitacion(grupo.agregarPuertaRecorrida(this), this.habitacion)
        case _ => throw new ElGrupoNoPuedeAbrirLaPuerta(this)
      }
    }
}

object salida extends Puerta(null, List.empty)

// Evaluar Orden superior -> Funcion que recibe otra funcion (la que matchea)
type Dificultad = Grupo => Boolean

val EstaCerrada: Dificultad = grupo =>
  grupo.tieneItem(llave) ||
    tieneLadronDeHabilidad(10)(grupo) ||
    (tieneLadron(grupo) && grupo.tieneItem(ganzuas))

val EstaEscondida: Dificultad = grupo =>
  tieneMagoCon(vislumbrar)(grupo) ||
    tieneLadronDeHabilidad(6)(grupo)

// Hechizo --> Dificultad  . Se evalua con EstaEncantada(hechizoEspecial)(grupo) 
def EstaEncantada(hechizo: Hechizo): Dificultad =
  grupo => tieneMagoCon(hechizo)(grupo)

//Object => Grupo => Boolean

val tieneLadron: Grupo => Boolean = grupo => grupo.heroes.exists(_.trabajo.isInstanceOf[Ladron])
def tieneMagoCon(hechizo: Hechizo): Grupo => Boolean = grupo => grupo.heroes.exists(_.hechizos().contains(hechizo))
def tieneLadronDeHabilidad(nivel: Int): Grupo => Boolean = grupo => grupo.heroes.exists(_.habilidadManos().exists(_ >= nivel))

// Implementacion vieja
//trait Dificutad {
//  def puedenSuperar(grupo: Grupo): Boolean
//}
//
//
//case object EstaCerrada extends Dificutad {
//  override def puedenSuperar(grupo: Grupo): Boolean =
//    grupo.tieneItem(llave) ||
//      grupo.tieneLadronDeHabilidad(10) ||
//      (grupo.tieneLadron && grupo.tieneItem(ganzuas))
//}
//
//case object EstaEscondida extends Dificutad {
//  override def puedenSuperar(grupo: Grupo): Boolean =
//    grupo.tieneMagoCon(vislumbrar) ||
//      grupo.tieneLadronDeHabilidad(6)
//}
//
//case class EstaEncantada(hechizo: Hechizo) extends Dificutad {
//  override def puedenSuperar(grupo: Grupo): Boolean =
//    grupo.tieneMagoCon(hechizo)
//}

