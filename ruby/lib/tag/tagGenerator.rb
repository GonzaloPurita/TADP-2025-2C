require_relative './tag'
require_relative '../annotation/annotationWrapper'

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
    instance_eval(&block) if block
    @root
  end

  def serialize(object) 
    # 1) Crear el wrapper en base al objeto
    #       - Internamente el initialize debería aplicar anotaciones de clase y de atributos
    annotationWrapper = AnnotationWrapper.new object


    # 2) Serializo el wrapper, que:
    #       - en caso de no tener anotaciones responde lo mismo que el objeto
    #       - en caso tenerlas responde modificado
    # tag = Tag.with_label(annotationWrapper.getClassName)
    tag = Tag.with_label(object.class.name.downcase)

    attributesNames = object.instance_variables.map { |a| a.to_s.delete('@') }
    attributesNames = attributesNames.filter do |attr_name|
      object.respond_to?(attr_name)
    end

    attributesNames.each do |attrName|
      value = object.send(attrName)
        case value
          when String, Numeric, NilClass, TrueClass, FalseClass
            tag.with_attribute(attrName, value)
          when Array 
            value.each { |child| tag.with_child(serialize(child))}
          else
            tag.with_child(serialize(value).with_label(attrName))
      end
    end
    tag
  end
end