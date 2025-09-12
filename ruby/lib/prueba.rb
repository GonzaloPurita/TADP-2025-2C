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

class Document
  def initialize(&block)
    dsl = ContextoDSL.new
    dsl.instance_eval(&block)
    @first_tag = dsl.hijos.first
  end

  def xml
    @first_tag.xml
  end

  def self.serialize(objeto)
    AutoXML.new.serializar_raiz(objeto)
  end
end

class AutoXML
  PRIMITIVAS = [String, Numeric, TrueClass, FalseClass, NilClass].freeze

  def serializar_raiz(objeto)
    construir_tag(objeto, etiqueta_de_clase(objeto))
  end

  private

  def construir_tag(objeto, etiqueta)
    tag = Tag.with_label(etiqueta)
    lectores(objeto).each do |atributo|
      valor = objeto.public_send(atributo)
      if primitivo?(valor)
        tag.with_attribute(atributo.to_s, valor)
      elsif valor.is_a?(Array)
        agregar_array(tag, valor)
      else
        tag.with_child(construir_tag(valor, atributo.to_s))
      end
    end
    tag
  end

  def agregar_array(tag_padre, arreglo)
    arreglo.each do |elem|
      if primitivo?(elem)
        tag_padre.with_child(Tag.with_label(etiqueta_de_clase(elem)).with_child(elem))
      elsif elem.is_a?(Array)
        hijo = Tag.with_label('array')
        agregar_array(hijo, elem)
        tag_padre.with_child(hijo)
      else
        tag_padre.with_child(construir_tag(elem, etiqueta_de_clase(elem)))
      end
    end
  end

  def lectores(objeto)
    objeto.instance_variables
          .map { |iv| iv.to_s.delete('@').to_sym }
          .select { |m| objeto.respond_to?(m) && objeto.method(m).arity == 0 }
  end

  def primitivo?(v)
    PRIMITIVAS.any? { |k| v.is_a?(k) }
  end

  def etiqueta_de_clase(o)
    o.nil? ? 'nil' : o.class.name.to_s.downcase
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
    @materias_aprobadas = materias_aprobadas
    @es_regular = es_regular
  end
end

class ContextoDSL
  attr_reader :hijos

  def initialize
    @hijos = []
  end

  def method_missing(nombre_etiqueta, *argumentos, &bloque)
    atributos = argumentos.first.is_a?(Hash) ? argumentos.first : {}
    etiqueta = Tag.with_label(nombre_etiqueta.to_s)
    atributos.each { |clave, valor| etiqueta.with_attribute(clave.to_s, valor) }

    if bloque
      contexto_interno = ContextoDSL.new
      valor_devuelto = contexto_interno.instance_eval(&bloque)
      if contexto_interno.hijos.any?
        contexto_interno.hijos.each { |hijo| etiqueta.with_child(hijo) }
      else
        etiqueta.with_child(valor_devuelto)
      end
    end

    @hijos << etiqueta
    nil
  end

  def respond_to_missing?(_nombre, _incluye_privado = false)
    true
  end
end


un_estado = Estado.new(3, 5, true)
un_alumno = Alumno.new("Matias", "123456-7", "1234567890", un_estado)

documento_manual = Document.new do
  alumno nombre: un_alumno.nombre, legajo: un_alumno.legajo do
    estado finales_rendidos: un_alumno.estado.finales_rendidos,
           materias_aprobadas: un_alumno.estado.materias_aprobadas,
           es_regular: un_alumno.estado.es_regular
  end
end

documento_automatico = Document.serialize(un_alumno)

puts documento_manual.xml
puts documento_automatico.xml
puts (documento_manual.xml == documento_automatico.xml)
