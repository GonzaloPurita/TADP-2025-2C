class Tag
  attr_reader :label, :attributes, :children

  def self.with_label(label)
    new(label)
  end

  def initialize(label)
    @label = label
    @attributes = {}
    @children = []  
  end

  def with_label(label)
    @label = label
    self
  end

  def with_attribute(label, value)
    @attributes[label] = value
    self
  end

  def with_child(child)
    @children << child
    self
  end

  def xml(level=0)
    if children.empty?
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

class TagGenerator
  @@current_tag = nil

  def self.createTag(symbol, *args, &block)
    tag = Tag.with_label(symbol) 
    args.first.each { |k, v| tag.with_attribute(k, v) } if args.first
    
    if block_given?
      previous_tag = @@current_tag 
      @@current_tag = tag
      
      result = instance_eval(&block)
      
      if result && !result.is_a?(Tag)
        tag.with_child(result)
      end
      
      @@current_tag = previous_tag 
    end
    
    tag
  end

  def self.method_missing(symbol, *args, &block)
    child_tag = createTag(symbol, *args, &block)
    
    if @@current_tag
      @@current_tag.with_child(child_tag)
    end
    
    child_tag
  end
end

class Document 
  attr_reader :root
  def initialize(&block_definition)
    instance_eval(&block_definition)
  end

  def method_missing(symbol, *args, &block)
    @root = TagGenerator.createTag(symbol, *args, &block)
  end

  def xml()
    puts @root.xml
  end

  ######################
  
  #####################


  def self.serialize(object)
    nombre = object.class.name.downcase

    tag = Tag.with_label(nombre)

    object.instance_variables.each do |key|
      attr_name = key.to_s.delete('@')  # Quito el @ a todas los atributos
        
      if object.respond_to?(attr_name) # Consulto al objeto si responde al atributo (si tiene getter)
        value = object.send(attr_name)

        case value
          when String, Numeric, NilClass, TrueClass, FalseClass
            tag.with_attribute(attr_name, value)
          when Array 
            value.each { |child| tag.with_child(serialize(child))}
          else
            tag.with_child(serialize(value))
        end
      end
    end
    tag
  end
end

documento = Document.new() do
	alumno nombre: "Matias", legajo: "123456-7" do
		telefono { "1234567890" }
    estado es_regular: true do
      finales_rendidos { 3 }
      materias_aprobadas { 5 }
    end
	end
end

documento.xml

puts '################################# PT #################################'
class Alumno
  attr_reader :nombre, :legajo, :estado
  def initialize(nombre, legajo, telefono, estado)
    @nombre = nombre
    @legajo = legajo
    @telefono = telefono
    @estado = estado
  end
end

class Estado
  attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
  def initialize(finales_rendidos, materias_aprobadas, es_regular)
    @finales_rendidos = finales_rendidos
    @es_regular = es_regular
    @materias_aprobadas = materias_aprobadas
  end
end

unEstado = Estado.new(3, 5, true)
unAlumno = Alumno.new("Matias","123456-8", "1234567890", unEstado)

documento_manual = Document.new do
  alumno nombre: unAlumno.nombre, legajo: unAlumno.legajo do
    estado finales_rendidos: unAlumno.estado.finales_rendidos,
           materias_aprobadas: unAlumno.estado.materias_aprobadas,  
           es_regular: unAlumno.estado.es_regular
  end
end

documento_automatico = Document.serialize(unAlumno)

puts documento_manual.xml
puts documento_automatico.xml  # Esto debe cumplirse

