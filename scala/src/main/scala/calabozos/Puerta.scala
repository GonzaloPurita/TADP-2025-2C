package calabozos

case class Puerta(dificultades: List[Dificultad], habitacion: Habitacion) {
  def puedenAbrir(grupo: Grupo): Boolean =
    grupo.tieneLadronDeHabilidadAlMenos(20) ||
      dificultades.forall(_.puedenSuperar(grupo))
}

trait Dificultad {
  def puedenSuperar(grupo: Grupo): Boolean
}

case object PuertaCerrada extends Dificultad {
  def puedenSuperar(grupo: Grupo): Boolean =
    grupo.cofreComun.contains(llave) ||
      grupo.tieneLadronDeHabilidadAlMenos(10) ||
      (grupo.tieneLadron && grupo.cofreComun.contains(ganzua))
}

case object PuertaEscondida extends Dificultad {
  def puedenSuperar(grupo: Grupo): Boolean =
    grupo.contieneHechizo("vislumbrar") ||
      grupo.tieneLadronDeHabilidadAlMenos(6)
}

case class PuertaEncantada(hechizo: String) extends Dificultad {
  def puedenSuperar(grupo: Grupo): Boolean = grupo.contieneHechizo(hechizo)
}

