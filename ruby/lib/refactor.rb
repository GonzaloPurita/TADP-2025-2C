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

document = Document.new() do
      alumno nombre: "Matias", legajo: "123456-7" do
        telefono { "1234567890" }
        estado es_regular: true do
          finales_rendidos { 3 }
          materias_aprobadas { 5 }
        end
      end
    end
  
document.xml

# class Alumno
#   ✨Ignore✨
#   attr_reader :nombre, :telefono
  
#   attr_reader :legajo, :estado
  
#   def initialize(nombre, legajo, telefono, estado, dni)
#     @nombre = nombre
#     @legajo = legajo
#     @telefono = telefono
#     @estado = estado
#     @dni = dni
#   end

#   ✨Ignore✨
#   def dni
#     @dni
#   end
# end

# ✨Ignore✨
# class Estado
#   attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
#   def initialize(finales_rendidos, materias_aprobadas, es_regular)
#     @finales_rendidos = finales_rendidos
#     @es_regular = es_regular
#     @materias_aprobadas = materias_aprobadas
#   end
# end


# ✨Label✨("estudiante")
# class Alumno
#   attr_reader :nombre, :legajo, :estado
#   def initialize(nombre, legajo, telefono, estado)
#     @nombre = nombre
#     @legajo = legajo
#     @telefono = telefono
#     @estado = estado
#   end

#   ✨Label✨("celular")
# unAlumno = Alumno.new("alumno", "1233", "45456", Estado.new(3, 5, "no"), "456454165874") 
# Document.serialize(unAlumno).xml
#   def telefono
#     @telefono
#   end
# end


# ✨Label✨("estudiante")
# # ✨Ignore✨
# class Alumno
#   ✨Ignore✨
#   attr_reader :nombre
#   def initialize(nombre)
#     @nombre = nombre
#   end
# end


# class Alumno
#   # ✨Ignore✨
#   attr_reader :nombre, :telefono

#   attr_reader :legajo, :estado

#   def initialize(nombre, legajo, telefono, estado, dni)
#     @nombre = nombre
#     @legajo = legajo
#     @telefono = telefono
#     @estado = estado
#     @dni = dni
#   end

#   ✨Label✨("telefono")
#   def dni
#     @dni
#   end
# end

# unAlumno = Alumno.new("alumno", 123, 255, "Caca", 454) 
# Document.serialize(unAlumno).xml
