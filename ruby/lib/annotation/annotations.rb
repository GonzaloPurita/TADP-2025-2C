class Label
  attr_reader :newLabel

  def initialize(newName = nil)
    raise "Error: no se puede poner la anotacion label sin atributo" if newName.nil?
    @newLabel = newName
  end

  def class_annotation?
    true
  end

  def getAttributeModifiedByAnnotation(tuple)
    attr_name, value = tuple
    
    name = @newLabel ? @newLabel : attr_name
    [name, value]
  end

  def apply(obj)
    original_class = obj.class
    label = @newLabel

    # La idea es que se redefina el metodo class.name pero intentando hacer eso rompi todo, entonces se puede mejorar seguro 
    obj.define_singleton_method(:nombre_de_label) do
      label
    end

    obj
  end

  
end

class ProcessingIgnoredField < StandardError; end

class Ignore
  def class_annotation?()
    true
  end

  def getAttributeModifiedByAnnotation(tuple)
    raise ProcessingIgnoredField, "Se debe ignorar la tupla"
  end

  def apply(obj)
    #TODO
    obj
  end
end

class Inline
  def initialize(&block)
    raise "Error: no se puede poner la anotacion inline sin bloque" if block.nil?
    @block = block
  end

  def valid?(obj)
    [String, Numeric, NilClass, TrueClass, FalseClass].any? { |klass| obj.is_a?(klass) }
  end

  def class_annotation?()
    false
  end

  def getAttributeModifiedByAnnotation(tuple)
    attr_name, value = tuple

    newValue = @block.call(value)
    if (!valid?(newValue))
      raise "luego de aplicar el bloque el campo no tiene un tipo representable con un atributo"
    end
    [attr_name, newValue]
  end
end

class Custom
  attr_reader :block

  def initialize(&block)
    raise "Error: la anotación Custom requiere un bloque" if block.nil?
    @block = block
  end

  def class_annotation?
    true
  end

  def applyCustomSerialization(object)
    TagGenerator.new.createTag(object, &@block)
  end
end