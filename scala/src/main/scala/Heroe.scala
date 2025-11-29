case class Caracteristicas(fuerza: Int, velocidad: Int, nivel: Int)

class Heroe(
  caracteristicas: Caracteristicas, 
  salud: Int,
  trabajo: Trabajo
  ){

  require(salud > 0, "La salud debe ser mayor que cero, sino se considera que está muerto")

  def recibirDanio(danio: Int): Try[Heroe] =
    Try.apply(copy(salud = salud - danio))

}

trait Trabajo {
  def fuerza(c: Caracteristicas): Int = c.fuerza
}

case object Guerrero extends Trabajo {
  override def fuerza(c: Caracteristicas): Int = c.fuerza + (c.fuerza*0.2*c.nivel).toInt
}

case class Ladron(habilidadManos: Int) extends Trabajo {
  def habilidadManos(c: Caracteristicas): Int = habilidadManos + c.nivel*3
}

case class Mago(hechizos: Map[Int, Hechizo]) extends Trabajo {
  def hechizosDisponibles(c: Caracteristicas): Set[Hechizo] = 
    hechizos.collect {
      case (nivelRequerido, hechizo) if c.nivel >= nivelRequerido => hechizo
    }.toSet
}


trait Hechizo 

trait CriterioDe