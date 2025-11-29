class Grupo(
    cofreComun: List[Item],
    integrantes: List[Heroe]
) {
    require(integrantes.nonEmpty, "El grupo debe tener al menos un integrante")

    def lider(): Heroe = integrantes.head

    def agregarItem(item: Item): Grupo = 
        this.copy(cofreComun = item :: cofreComun)

     def recibirDanio(danio: Int): Try[Grupo] = {
    Try{
      this.copy(heroes = heroes.flatMap(_.recibirDanio(danio).toOption))
    }
  }
}

trait Item