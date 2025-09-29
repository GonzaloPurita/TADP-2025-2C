require_relative '../annotation/annotations'
require_relative '../tag/tagGenerator'

# Main
def method_missing(annotation, *attr, &block)
  if annotation.to_s.start_with?("✨") && annotation.to_s.end_with?("✨")
    #puts "entre a estrellita"
    AnnotationFactory.createAnnotation(annotation, *attr, &block)
  else
    super
  end
end

class AnnotationFactory
  @@pendientes = []
  
  def self.pendientes
    @@pendientes
  end
  
  def self.resetPendientes
    @@pendientes = []
  end
  
  def self.createAnnotation(annotation, *attr, &block)
    annotation_name = annotation.to_s.delete("✨")
    begin
      annotation_class = Object.const_get(annotation_name)
    rescue NameError
      raise "Annotation inexistente: #{annotation_name}"
    end
    
    # Crear la annotation
    annotation_instance = annotation_class.new(*attr, &block)
    # puts "esta es la instancia de la annotation creada #{annotation_instance}"
    @@pendientes << annotation_instance
  end
end


class SerializerWrapper 

  def initialize(obj)
    @tagGenerator = TagGenerator.new
    @obj = obj
  end

  def class_name 
    @obj.class.name
  end

  def attributes
    @obj.instance_variables.map do |var|
      [var.to_s.delete("@"), @obj.instance_variable_get(var)]
    end.to_h
  end

  def methods 
    @obj.public_methods(false).map do |attr_name|
      [attr_name.to_s, @obj.send(attr_name)]
    end.to_h
  end

  def getClass_annotations
    @obj.class.getClassAnnotations
  end

  # def newObject
  #   anns = @obj.class.getClassAnnotations.values
  #   final_obj = anns.reduce(@obj) do |seed, ann|
  #   ann.apply(seed)  
  #   end
  #   final_obj
  # end

  def serialize(obj)
    anns = obj.class.getClassAnnotations.values
    nuevo_obj = obj.clone

    final_obj = anns.inject(nuevo_obj) do |seed, ann|
      ann.apply(seed)
    end

    @tagGenerator.serialize(final_obj)
  end

end

module MixinAnnotattions

  def inherited(subclass)
    subclass.instance_variable_set(:@class_annotations, {})

    if AnnotationFactory.pendientes && !AnnotationFactory.pendientes.empty?
      class_annotations = subclass.instance_variable_get(:@class_annotations)
      AnnotationFactory.pendientes.each do |ann| 
        puts "esta es la annotation que estoy guardando #{ann}"
        class_annotations[subclass.name] = ann 
      end
      AnnotationFactory.resetPendientes
    end
    super(subclass)
  end

  def method_added(method)

    if AnnotationFactory.pendientes && !AnnotationFactory.pendientes.empty?
      class_annotations = self.instance_variable_get(:@class_annotations)
      AnnotationFactory.pendientes.each do |ann| 
        puts "esta es la annotation que estoy guardando #{ann}"
        class_annotations[method] = ann 
      end
      AnnotationFactory.resetPendientes
    end
    super(method)
  end

  # def getClassAnnotations()
  #   if self.instance_variable_defined?(:@class_annotations)
  #     self.instance_variable_get(:@class_annotations)
  #   else
  #     {}
  #   end
  # end

  def getClassAnnotations
    @class_annotations || {}
  end

end

class Class
  prepend MixinAnnotattions

  def getClassAnnotations
    @class_annotations || {}
  end
end

✨Label✨("personita")
✨Ignore✨
class Persona 

  attr_reader :personalidad

  def initialize(nombre, edad)
    @nombre = nombre
    @edad = edad
  end

  #✨Label✨("nombrecito")
  def getNombre 
    @nombre
  end

  #✨Ignore✨
  def getEdad 
    @edad
  end

end


pepito = Persona.new("pablo", 20)

s = SerializerWrapper.new(pepito)

puts s.getClass_annotations.inspect


puts s.serialize(pepito).xml


#puts Persona.getClassAnnotations