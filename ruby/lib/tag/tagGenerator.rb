require_relative './tag'
require_relative '../annotation/annotationManager'

class TagGenerator
  def initialize
    @current_tag = nil
    @root = nil
  end

  def method_missing(symbol, *args, &block)
    tag = Tag.with_label(symbol.to_s)

    if args.first
      args.first.each do |clave, valor| 
        tag.with_attribute(clave, valor)
      end
    end

    @root ||= tag

    if @current_tag
      @current_tag.with_child(tag)
    end

    if block
      prev = @current_tag
      @current_tag = tag

      result = instance_eval(&block)

      if result && !result.is_a?(Tag)
        tag.with_child(result)
      end
      @current_tag = prev
    end
    tag
  end

  def setRoot(newTag)
    @root = newTag
    @current_tag = newTag
  end

  def createTag(object=nil, &block)
    if object 
      # SetRoot para que cuando adentro del bloque se tengan hijos se guarden en el tag padre (el de object)
      setRoot(Tag.with_label(AnnotationManager.getNameModifiedByAnnotations(object)))
      instance_exec(object, &block) if block # object, al llegar al estado en estado.es_regular como recibió el object como parámetro sabe a quién pedirselo
    else
      instance_eval(&block) if block
    end
    @root
  end

  # def serialize(object) 
  #   customAnnotation = AnnotationManager.getCustomAnnotation(object)
     
  #   if !customAnnotation.nil?
  #     nuevoTag = customAnnotation.applyCustomSerialization(object)
  #     return nuevoTag
  #   end

  #   nameModifiedByAnnotations = AnnotationManager.getNameModifiedByAnnotations(object)
  #   return nil if nameModifiedByAnnotations.nil?
  #   tag = Tag.with_label(nameModifiedByAnnotations)
  #   attributesModifiedByAnnotations = AnnotationManager.getAttributesModifiedByAnnotations(object)

  #   attributesModifiedByAnnotations.each do |attrName, value|
  #       case value
  #         when String, Numeric, NilClass, TrueClass, FalseClass
  #           tag.with_attribute(attrName, value)
  #         when Array 
  #           value.each { |child| tag.with_child(serialize(child))}
  #         else
  #           if !AnnotationManager.getIgnoreAnnotation(value).nil?
  #           else
  #             tag.with_child(serialize(value))
  #           end
  #     end
  #   end
  #   tag
  # end

  def serialize(obj) 

    tag = Tag.with_label(obj.nombre_de_label)

    attributesModifiedByAnnotations.each do |attrName, value|
        case value
          when String, Numeric, NilClass, TrueClass, FalseClass
            tag.with_attribute(attrName, value)
          when Array 
            value.each { |child| tag.with_child(serialize(child))}
          else
            if !AnnotationManager.getIgnoreAnnotation(value).nil?
            else
              tag.with_child(serialize(value))
            end
      end
    end
    tag
  end
    
end
