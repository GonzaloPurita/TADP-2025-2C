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
end

class ProcessingIgnoredField < StandardError; end

class Ignore
  def class_annotation?()
    true
  end

  def getAttributeModifiedByAnnotation(tuple)
    raise ProcessingIgnoredField, "Se debe ignorar la tupla"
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
  def initialize(&block)
    raise "Error: no se puede poner la anotacion custom sin bloque" if block.nil?
    @block = block
  end

  def apply(object)
    puts "llamo a document con #{object} y #{@block}"
    Document.new(object, &@block)
  end


  def class_annotation?()
    true
  end
end