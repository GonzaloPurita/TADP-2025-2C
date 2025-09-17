class Tag
  attr_reader :label, :attributes, :children

  def self.with_label(label)
    new(label)
  end

  def initialize(label=nil, attributes=nil, children=nil, &bloque)
    @label = label
    @attributes = {}
    @children = []


    with_attribute(attributes) if attributes

    if bloque 
    resultado = instance_eval(&bloque) # guardmaos los resultados cuando no son tags, por ejemplo el telefono o los numeros
    with_child(resultado) unless resultado.is_a?(Tag) # y lo guardamos como un hijo ya que la función xml_children ya contempla el caso de que no sean tags
    end                                               # pero ponemos la condicion para que no guarde en caso de que sean tags ya que en el metodo missing ya se hace eso
  end

  def method_missing(symbol, *args, &block)
      nuevo_hijo = Tag.new(symbol, *args, &block)
      with_child(nuevo_hijo)
      #self          
  end
    

  def with_label(label)
    @label = label
    self
  end

  def with_attribute(atributos)
    if atributos.is_a?(Hash)
      atributos.each { |k, v| @attributes[k] = v }
    end
    #@attributes[label] = value

    self
  end

  def with_child(child)
    @children << child
    self
  end

  def xml(level=0)

    if label.nil?

    xml_children(level)

    elsif children.empty?
      "#{"\t" * level}<#{label}#{xml_attributes}/>"
    else
      "#{"\t" * level}<#{label}#{xml_attributes}>\n#{xml_children(level + 1)}\n#{"\t" * level}</#{label}>"
    end
  end

  private

  def xml_children(level)
    self.children.map do |child|
      if child.is_a? Tag
        child.xml(level)
      else
        xml_value(child, level)
      end
    end.join("\n")
  end

  def xml_attributes
    self.attributes.map do |name, value|
      "#{name}=#{xml_value(value, 0)}"
    end.xml_join(' ')
  end

  def xml_value(value, level)
    "\t" * level + if value.is_a? String
      "\"#{value}\""
    else
      value.to_s
    end
  end
end

class Array
  def xml_join(separator)
    self.join(separator).instance_eval do
      if !empty?
        "#{separator}#{self}"
      else
        self
      end
    end
  end
end

class Document 

  def initialize(&bloque)
    @tag_padre = Tag.new(&bloque) # Abstraccion que lo solucione
  end

  def xml
    puts @tag_padre.xml
  end

  def self.get_nombre(unObjeto)
    unObjeto.class.name.downcase
  end

  def self.get_atributos(unObjeto)
    getters = unObjeto.public_methods(false) # quiero saltear los heredados??? Persona -> Alumno. Posible test. mas como la de valen.
    atributos = getters.map { |x| [x, unObjeto.send(x)]}.to_h
    atributos
  end


  def self.serialize(unObjeto)
    nombre = get_nombre(unObjeto) # logica en document? no
    attrs = get_atributos(unObjeto)

    tag = Tag.new.with_label(nombre)

    attrs.each do |clave, valor|
      case valor
      when String, Numeric, NilClass, TrueClass, FalseClass
        tag.with_attribute({clave => valor})
      when Array 
        valor.each { |hijo| tag.with_child(serialize(hijo))}
      else
        tag.with_child(serialize(valor))
      end
    end

    tag
  end

end


