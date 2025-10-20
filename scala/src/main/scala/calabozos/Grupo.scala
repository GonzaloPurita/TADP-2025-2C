package calabozos

case class Grupo(heroes: List[Heroe], cofreComun: List[Item]) {
  def lider: Option[Heroe] = heroes.headOption

  def tieneLadron: Boolean =
    unaHabilidadDeManosCumpleCon(_.isDefined)

  def tieneLadronDeHabilidadAlMenos(nivel: Int): Boolean =
    unaHabilidadDeManosCumpleCon(_.exists(_ >= nivel))

  def contieneHechizo(hechizo: String): Boolean = unHeroeCumpleCon(_.hechizosDisponibles.contains(hechizo))
  
  private def unaHabilidadDeManosCumpleCon(f: Option[Int] => Boolean): Boolean =
  unHeroeCumpleCon(h => f(h.habilidadManos))

  private def unHeroeCumpleCon(f: Heroe => Boolean): Boolean =
  heroes.exists(heroe => f(heroe))
  
}
