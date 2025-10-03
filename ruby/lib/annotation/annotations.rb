class Label
  attr_reader :newLabel

  def initialize(newName = nil)
    raise "Error: no se puede poner la anotacion label sin atributo" if newName.nil?
    @newLabel = newName
  end

  def class_annotation?
    true
  end

  def applyClass(wrap) 
    wrap.setClassName(@newLabel)
  end

  def applyMethod(wrap, method)
    wrap.changeAttributeName(method, @newLabel)
  end
end

class ProcessingIgnoredField < StandardError; end

class Ignore
  def class_annotation?()
    true
  end

  def applyClass(wrap) 
  end

  def applyMethod(wrap, method)
    wrap.ignoreAttribute(method)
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

  def applyMethod(wrap, method)
    newValue = @block.call(wrap.send(method))
    wrap.changeAttributeValue(method, newValue)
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

  def applyClass(wrap)
    TagGenerator.new.createTag(wrap, &@block)
  end
end

