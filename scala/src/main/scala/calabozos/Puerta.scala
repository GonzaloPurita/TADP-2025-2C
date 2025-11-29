package calabozos

import scala.util.{Failure, Success, Try}

class ElGrupoNoPuedeAbrirLaPuerta(puerta: Puerta)
  extends RuntimeException("El grupo no pudo abrir la puerta: " + puerta)

case class Puerta(habitacion: Habitacion, dificultades: List[Dificultad]) {
  def puedeSerAbiertaPor(grupo: Grupo): Boolean = {
    tieneLadronDeHabilidad(20)(grupo) ||
      dificultades.forall(d => d(grupo))
  }

  def abrir(grupo: Grupo): Try[Grupo] = {
    if (!puedeSerAbiertaPor(grupo)) Failure(new ElGrupoNoPuedeAbrirLaPuerta(this))
    else recorrerHabitacion(grupo.agregarPuertaRecorrida(this), this.habitacion)
  }
  
}

object salida extends Puerta(null, List.empty) {
  @Override
  override def abrir(grupo: Grupo): Try[Grupo] = Success(grupo)
}

type Dificultad = Grupo => Boolean


val EstaCerrada: Dificultad = grupo =>
  grupo.tieneItem(llave) ||
    tieneLadronDeHabilidad(10)(grupo) ||
    (tieneLadron(grupo) && grupo.tieneItem(ganzuas))

val EstaEscondida: Dificultad = grupo =>
  tieneMagoCon(vislumbrar)(grupo) ||
    tieneLadronDeHabilidad(6)(grupo)


def EstaEncantada(hechizo: Hechizo): Dificultad =
  grupo => tieneMagoCon(hechizo)(grupo)


val tieneLadron: Grupo => Boolean = grupo => grupo.heroes.exists(_.trabajo.isInstanceOf[Ladron])
def tieneMagoCon(hechizo: Hechizo): Grupo => Boolean = grupo => grupo.heroes.exists(_.hechizos().contains(hechizo))
def tieneLadronDeHabilidad(nivel: Int): Grupo => Boolean = grupo => grupo.heroes.exists(_.habilidadManos().exists(_ >= nivel))



