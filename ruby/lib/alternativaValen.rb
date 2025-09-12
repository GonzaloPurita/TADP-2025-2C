class Document
  attr_reader :tag
  
  def initialize(&block) # Voy a recibir un bloque de código
    @tag = instance_eval(&block) if block_given? # Ese bloque de código lo evalúo (me va a devolver un tag)
  end

  def method_missing(tagName, *args, &block) # Al evaluar el bloque va a pensar que el nombre del tag es un método, method_missing
    tag = Tag.new(tagName, *args, &block) # Le delego la responsabilidad al tag para que se cree
    tag
  end

  def self.serialize(object) # Lo defino como método de clase
    document = new
    tag = document.buildAutomaticTag(object)
    document.instance_variable_set(:@tag, tag)
    document
  end

  def buildAutomaticTag(object, name=nil)
    attributes = {}
    children = []
    # Recorro los atributos con getters 
    object.instance_variables.each do |var|
      attr_name = var.to_s.delete('@')  # Quito el @ a todas los atributos
      
      if object.respond_to?(attr_name) # Consulto al objeto si responde al atributo (si tiene getter)
        value = object.send(attr_name)

        # Evaluo si es String, Bool, Numeric o nil
        if value.is_a?(String) || [true, false].include?(value) || value.is_a?(Numeric) || value.nil?
          attributes[attr_name.to_sym] = value # Lo paso a símbolo y lo asocio al diccionario de atributos

          # Evaluo si es array, serializo cada uno como objetos y los agrego como hijos
        elsif value.is_a?(Array)
          value.each do |child|
            child_tag = buildAutomaticTag(child, attr_name)
            children << child_tag
          end
        else
          # Si es un objeto complejo, lo serializo recursivamente
          child_tag = buildAutomaticTag(value, attr_name)
          children << child_tag
        end
      end
    end

    # Crear el tag
    tag_name = name.nil? ? object.class.name.downcase : name
    tag = Tag.new(tag_name)

    # Agregar atributos
    if attributes.size != 0
      attributes.each do |key, value|
        tag.with_attribute(key, value)
      end
    end
    
    # Agregar hijos
    if children.size != 0
      children.each do |child|
        tag.with_child(child)
      end
    end
    
    tag
  end
  
  def xml
    @tag.xml 
  end
end

class Tag
  attr_reader :label, :attributes, :children
  def self.with_label(label)
    new(label)
  end
  
  def initialize(label, *args, &block)
    @label = label
    @attributes = {}
    @children = []

    # Args es tipo {nombre: "Matias", legajo: "123456-7"}, lo tengo que recorrer
    args.each { |arg| 
      if arg.is_a?(Hash)
        arg.each { |key,value| with_attribute(key,value) }
      end
    }

    if block_given? # Si me dan un bloque lo evalúo
      content = instance_eval(&block) # Si es algo plano como un Number o un String lo guardo
      with_child(content) unless content.is_a?(Tag) || content.nil? ## Agrego el contenido como hijo solo si no es un Tag, sino me los estaría guardando duplicado por el "with_child" de method_missing
    end
  end

  def method_missing(label, *args, &block)
    tag = Tag.new(label, *args, &block) # Cuando dentro de un tag tengo otros tags 
    with_child(tag)
    tag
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

documento = Document.new do
	alumno nombre: "Matias", legajo: "123456-7" do
		telefono { "1234567890" }
    estado es_regular: true do
      finales_rendidos { 3 }
      materias_aprobadas { 5 }
    end
	end
end


documento1 = Document.new {
  edificio ubicacion: "San Carlos 1244" do
    residentes do
      residente nombre: "Valentin" do
        perro { "Praga" }
      end
      residente nombre: "Gonza" do
        perro { "Toto" }
      end
    end
    amenities do
      pileta { "Calentita" }
    end
  end
}  

puts "---------------------------------- PRUEBA ALUMNO PT1 ----------------------------------"
puts documento.xml
puts "---------------------------------- PRUEBA HOTEL ----------------------------------"
puts documento1.xml

puts "---------------------------------- PRUEBA ALUMNO PT2 ----------------------------------"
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
puts "----------------- MANUAL"
puts documento_manual.xml
puts "----------------- AUTO"
puts documento_automatico.xml
