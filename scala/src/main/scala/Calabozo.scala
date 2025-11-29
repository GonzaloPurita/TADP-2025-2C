class Calabozo


class Puerta (
    dificultades: List[Dificultad],
    habitacion: Habitacion
){

    def puedeSerAbiertaPor(grupo: Grupo): Boolean = 
        NivelDeLadron(20)(grupo) || dificultades.forall(dificultad => dificultad(grupo))
}

type Dificultad = Grupo => Boolean

val estaCerrada: Dificultad = TieneItem(llave) || (NivelDeLadron(10) && TieneItem(ganzuas))
val estaEscondida: Dificultad = MagoConHechizo(vislumbrar) || NivelDeLadron(6)
def estaEncantada(hechizo: Hechizo): Dificultad = MagoConHechizo(hechizo)

object TieneItem {
    def apply(item: Item): Dificultad = _.cofreComun.contains(item)
}

object NivelDeLadron {
    def apply(nivelMinimo: Int): Dificultad = grupo => 
        grupo.heroes.exists {
            case LadronExtractor(habilidad) => habilidad >= nivelMinimo
            case _ => false
        }
}


object MagoConHechizo {
    def apply(hechizo: Hechizo): Dificultad = grupo => 
        grupo.heroes.exists {
            case MagoExtractor(hechizos) => hechizos.contains(hechizo)
            case _ => false
        }
}

object LadronExtractor {
    def unapply(heroe: Heroe): Option[Int] = heroe.trabajo match {
        case ladron: Ladron => Some(ladron.habilidadManos(heroe.caracteristicas))
        case _ => None
    }
}

object MagoExtractor {
    def unapply(heroe: Heroe): Option[Set[Hechizo]] = heroe.trabajo match {
        case mago: Mago => Some(mago.hechizosDisponibles(heroe.caracteristicas))
        case _ => None
    }
}


