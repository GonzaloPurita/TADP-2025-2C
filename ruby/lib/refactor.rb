require_relative './annotation/annotations'
require_relative './tag/tagGenerator'
require_relative './tag/tag'
require_relative 'document'
require_relative 'array'
require_relative './annotation/annotationFactory'
require_relative './annotation/annotationAssociator'

# Main
def method_missing(annotation, *attr, &block)
  if annotation.to_s.start_with?("✨") && annotation.to_s.end_with?("✨")
    AnnotationFactory.createAnnotation(annotation, *attr, &block)
  else
    super
  end
end

class Class
  alias_method :original_attr_reader, :attr_reader
  
  def inherited(context)
    AnnotationAssociator.addAnnotationsToClass(context)
  end

  def attr_reader(*atributes)
    AnnotationAssociator.addAnnotationsToMethods(*atributes, self)
    original_attr_reader(*atributes)
  end
  
  def method_added(method) # se dispara cuando se define un metodo
    AnnotationAssociator.addAnnotationsToMethods(method, self)
  end
end


✨Custom✨ do |estado|
  regular { estado.es_regular }
  pendientes { estado.materias_aprobadas - estado.finales_rendidos }
end
class EstadoCustom2
  attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
  def initialize(finales_rendidos, materias_aprobadas, es_regular)
    @finales_rendidos = finales_rendidos
    @es_regular = es_regular
    @materias_aprobadas = materias_aprobadas
  end
end # Estado

estado = EstadoCustom2.new(10, 12, true)
Document.serialize(estado).xml