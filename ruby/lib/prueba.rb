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

gabi = Tag
  .with_label('persona')
  .with_attribute('nombre', 'Gabriel')
  .with_child(
    Tag
      .with_label('telefono')
      .with_child('12345678')
  )
  .with_child(
    Tag
      .with_label('email')
      .with_child('gajuarez@...')
  )
  .with_child(
    Tag
      .with_label('activo')
      .with_child(true)
  )

puts gabi.xml

class Documento
  def initialize(&block)
    dsl_context = ContextoDSL.new
    dsl_context.instance_eval(&block) #evaluo el bloque en dsl context

    @first_tag = dsl_context.hijos.first #agarro la unica raiz
  end

  def xml
    @first_tag.xml #imprimo el xml 
  end
end


class ContextoDSL
  attr_reader :hijos

  def initialize
    @hijos = []
  end

  def method_missing(nombre_etiqueta, *argumentos, &bloque)
    atributos = argumentos.first.is_a?(Hash) ? argumentos.first : {} #si el primer argumento es un hash son atributos, sino vacio

    etiqueta = Tag.with_label(nombre_etiqueta.to_s) #transformo la etiqueta a string

    atributos.each do |clave, valor|
      etiqueta.with_attribute(clave.to_s, valor)
    end

    if bloque
      contexto_interno = ContextoDSL.new
      valor_devuelto = contexto_interno.instance_eval(&bloque)

      if contexto_interno.hijos.any?
        contexto_interno.hijos.each do |hijo|
          etiqueta.with_child(hijo)
        end
      else
        etiqueta.with_child(valor_devuelto)
      end
    end

    @hijos << etiqueta #agrego la etiqueta creada

    nil
  end

  def respond_to_missing?(_nombre, _incluye_privado = false)
    true
  end
end


documento = Documento.new do
	alumno nombre: "Matias", legajo: "123456-7" do
		telefono { "1234567890" }
            estado es_regular: true do
              finales_rendidos { 3 }
              materias_aprobadas { 5 }
            end
	end
end

puts documento.xml
