module ClassNameChanger
  def changeClassName(newName)
    @newName = newName
    nil
  end

  def className()
    if @newName.nil?
      @object.class.name.downcase
    else
      @newName
    end
  end
end

module AttributeIgnorer
  def ignoreAttribute(attributeName)
    @ignored_attributes ||= Set.new
    @ignored_attributes.add(attributeName.to_sym)
    nil
  end

  def ignored_attributes
    @ignored_attributes ||= Set.new
    @ignored_attributes.dup.to_a
  end
end


module AttributeNameChanger
  def changeAttributeName(ogName, newName)
    unless @object.respond_to?(ogName)
      raise NoMethodError, "El objeto no tiene el método '#{ogName}'"
    end

    # Si ya existía un mapeo, eliminarlo
    if @method_mappings.key?(ogName)
      old_new_name = @method_mappings[ogName]
      if respond_to?(old_new_name)
        singleton_class.remove_method(old_new_name)
      end
      @method_mappings.delete(ogName)
    end

    # Crear el nuevo mapeo
    @method_mappings[ogName] = newName

    # Definir el nuevo método dinámicamente en el wrapper
    define_singleton_method(newName) do |*args, &block|
      @object.send(ogName, *args, &block)
    end

    nil
  end

  def method_mappings
    @method_mappings.dup
  end
end


module AttributeValueChanger
  def changeAttributeValue(attributeName, &block)
    @value_changers[attributeName.to_sym] = block
    nil
  end
end


class Wrapper
  include ClassNameChanger
  include AttributeNameChanger
  include AttributeIgnorer
  include AttributeValueChanger

  def initialize(object)
    @object = object
    @newName = nil
    @method_mappings = {}
    @value_changers = {}
    @ignored_attributes = Set.new
  end

  def method_missing(method_name, *args, &block)
    if !method_name.to_s.end_with?('=') && @value_changers.key?(attr_name)
      return @value_changers[attr_name].call(@object)
    end
    
    @object.respond_to?(method_name) ? @object.send(method_name, *args, &block) : super
  end

  def respond_to_missing?(method_name, include_private = false)
    if @ignored_attributes.include?(method_name)
      false
    else
      @object.respond_to?(method_name, include_private) || super
    end
  end

  def instance_variables
    # Obtengo las variables de instancia originales del objeto
    original_vars = @object.instance_variables
    
    # Mapear los nombres según los cambios
    mapped_vars = original_vars.map do |var|
      attr_name = var.to_s[1..]  # "name", "age"
      attr_symbol = attr_name.to_sym
      
      # Buscar si hay un mapeo para este atributo
      if @method_mappings.key?(attr_symbol)
        new_attr_name = @method_mappings[attr_symbol]
        "@#{new_attr_name}".to_sym
      else
        var
      end
    end
    
    mapped_vars
  end
end

class Person
  attr_accessor :name, :age
  
  def initialize(name, age)
    @name = name
    @age = age
  end
  
  def greet
    "Hola, soy #{@name}"
  end
end

person = Person.new("Juan", 30)
wrapped_person = Wrapper.new(person)
puts wrapped_person.respond_to?("name")
# wrapped_person.ignoreAttribute("name")
# puts wrapped_person.respond_to?("name")
wrapped_person.changeAttributeValue(:name) { |person| "Sr. #{person.name}" }
wrapped_person.name