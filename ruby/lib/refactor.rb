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

✨Label✨("estudiante")
    class AlumnoLabel
      attr_reader :nombre, :legajo
      def initialize(nombre, legajo, telefono)
        @nombre = nombre
        @legajo = legajo
        @telefono = telefono
      end

      ✨Label✨("celular")
      def telefono
        @telefono
      end
    end
    
    unAlumno = AlumnoLabel.new("gonza", "1234566", "123456689")
    documento_automatico_alumno = Document.serialize(unAlumno)

    documento_automatico_alumno.xml