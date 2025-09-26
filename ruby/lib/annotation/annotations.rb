class Label
  attr_reader :newLabel

  def initialize(newName = nil)
    raise "Error: no se puede poner la anotacion label sin atributo" if newName.nil?
    @newLabel = newName
  end

  def class_annotation?
    true
  end
end

class Ignore
  def class_annotation?()
    true
  end
end

class Inline
  def initialize(&block)
    raise "Error: no se puede poner la anotacion inline sin bloque" if block.nil?
    @block = block
  end

  def class_annotation?()
    false
  end

  def serializeField(field)
    @block.call(field)
  end
  
end


class Custom
  def class_annotation?()
    true
  end
end