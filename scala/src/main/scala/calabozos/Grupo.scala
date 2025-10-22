package calabozos

case class Grupo(heroes: List[Heroe], cofreComun: List[Item]) {
  def lider: Option[Heroe] = heroes.headOption

  def tieneLadron: Boolean =
    unaHabilidadDeManosCumpleCon(_.isDefined)

  def tieneLadronDeHabilidadAlMenos(nivel: Int): Boolean =
    unaHabilidadDeManosCumpleCon(_.exists(_ >= nivel))

  def contieneHechizo(hechizo: String): Boolean = unHeroeCumpleCon(_.hechizosDisponibles.contains(hechizo))
  
  def subirNivel :Grupo = this.copy(heroes=heroes.map(_.subirDeNivel))
  
  def recibirDanio(danio: Int) : Grupo = 
    this.copy(heroes=heroes.flatMap(_.recibirDanio(danio)))

  def recibirDanioEquitativamente(danio: Int): Grupo =
    recibirDanio(danio / heroes.length)
  
  private def unaHabilidadDeManosCumpleCon(f: Option[Int] => Boolean): Boolean =
    unHeroeCumpleCon(h => f(h.habilidadManos))

  private def unHeroeCumpleCon(f: Heroe => Boolean): Boolean = heroes.exists(heroe => f(heroe))
  
}
