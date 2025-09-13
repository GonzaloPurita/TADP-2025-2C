require_relative 'annotations'

class Document
  attr_reader :raiz

  def initialize(&definicion_del_document)
    instance_eval(&definicion_del_document) if definicion_del_document # cuando se instancia, ejecuta el bloque en el contexto de la instancia de Document. Osea va a ejecutar todo lo que esta dentro antes de hacer doc.xml
  end

  def xml
    puts @raiz.xml
  end

  def self.serialize(clase) # con self lo hago metodo de clase
    # primero verifico si hay una annotation Label
    annotations = clase.class.instance_variable_get(:@annotations) || [] # las annotations ya deberian estar cargadas cuando se creo la clase, usando el hook de Class
    annotation_label = annotations.find { |etiqueta| etiqueta.is_a?(Label) }
    nombreClase_enMinuscula = if annotation_label
                                annotation_label.nuevoLabel # getter del nombre del annotation
                              else
                                clase.class.to_s.downcase
                              end

    raiz = Tag.with_label(nombreClase_enMinuscula)

    # Obtengo todos los métodos con getter (filtrando los que no sean setters y no reciban parámetros)
    atributos_con_getter = clase.class.instance_methods(false).select { |metodo| 
      !metodo.to_s.end_with?('=') &&  # No son setters --> hago esto porque aparte que me estoy fijando en los getters, si yo tengo un attr_accessor solo quiero el getter
      clase.class.instance_method(metodo).arity == 0  # No reciben parámetros
    }

    # estos son atributos de la raiz
    atributos_tipos_basicos = atributos_con_getter.select { |attr|
      valor = clase.send(attr)  # como es un getter, si le envio el mensaje a la clase, me deberia devolver el valor
      es_tipo_basico?(valor)
    }
    atributos_tipos_basicos.each { |attr|
      raiz.with_attribute(attr, clase.send(attr)) # le cargo los atributos a la raiz
    }

    atributos_arrays = atributos_con_getter.select { |attr|
      valor = clase.send(attr)
      valor.is_a?(Array)
    }
    atributos_arrays.each { |attr|
      clase.send(attr).each do |elemento| # recorro el array (es lo que me devuelve el getter)
        raiz.with_child(self.serialize(elemento).raiz) # recursividad volviendo a llamar a Document para serializar el elemento, y poner su raiz como hijo del raiz posta
      end
    }

    # atributos sobrantes
    atributos_objetos = atributos_con_getter - atributos_tipos_basicos - atributos_arrays
    atributos_objetos.each { |attr|
      objetoDelGetter = clase.send(attr)
      objetoSerializado = self.serialize(objetoDelGetter) # recursividad
      objetoSerializado.raiz.with_label(attr.to_s) # le cambio el nombre del Tag raiz para que sea el nombre del atributo y no de la clase (creo q es lo mismo)
      raiz.with_child(objetoSerializado.raiz)
    }
    
    #raiz.xml
    Document.new { @raiz = raiz } # devuelvo la instancia de Document con la raiz creada
  end

  def self.es_tipo_basico?(valor) # es un metodo de clase porque lo estoy llamando desde otro metodo de clase en donde self es Document y no la instancia
    valor.is_a?(String) || 
    valor.is_a?(Numeric) ||
    valor.is_a?(TrueClass) || 
    valor.is_a?(FalseClass) || 
    valor.nil?
  end

  def method_missing(label, *args, &bloque)
    if @raiz.nil?

      aux = Tag.with_label('__aux__') # genero un tag auxiliar
      aux.send(label, *args, &bloque) # entra al method_missing del tag
      @raiz = aux.children.first # se le setea el hijo al aux cuando le hago el self.with_child(@hijo)

    else
      super # siempre delegar en super
    end
  end
end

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

  def method_missing(metodoLabel, *args, &bloque)
    if !@label.nil? # este @label es de alumno, que es un string del constructor
      @hijo = Tag.with_label(metodoLabel.to_s) # @hijo es la instancia que creo, por eso en la linea 65 puedo usarlo
      self.with_child(@hijo) # setearle a la clase padre, el hijo recien instanciado. Ej: al alumno le seteo el hijo telefono
      
      if args.first
        args.first.each do |clave, valor| 
          @hijo.with_attribute(clave, valor)
        end
      end

      if bloque
        contenido = @hijo.instance_eval(&bloque) 

        unless contenido.is_a?(Tag) || contenido.nil?
          @hijo.with_child(contenido)
        end
      end
    else
      super
    end
  end

  def with_label(label) # instancio el label
    @label = label
    self
  end

  def with_attribute(label, value) # seteo lo atributos al label
    @attributes[label] = value
    self
  end

  def with_child(child) # seteo los hijos al label
    @children << child
    self
  end

  def xml(level=0)
    if children.empty? # si el label no tiene hijos mustra el label con los atributos y listo
        "#{"\t" * level}<#{label}#{xml_attributes}/>"
    else # si los tiene, muestra el label y llama recursivamente al resto de hijos para que hagan lo mismo
      "#{"\t" * level}<#{label}#{xml_attributes}>\n#{xml_children(level + 1)}\n#{"\t" * level}</#{label}>"
    end
  end

  private

  def xml_children(level)
    self.children.map do |child|
      if child.is_a? Tag
        child.xml(level)
      else
        xml_value(child, level) # si el hijo no es un tag, que lo imprima
      end
    end.join("\n")
  end

  def xml_attributes # muestra los atributos
    self.attributes.map do |name, value|
      "#{name}=#{xml_value(value, 0)}" # si no es un string lo paso a string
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

module Kernel # al definirlo en el mixin Kernel, no afecto directamente a la mayoria de objetos que dependen de Object
  def method_missing(nombre, *args, &bloque) # en el nombre va a llegar la annotation
    if nombre.to_s.start_with?("✨") && nombre.to_s.end_with?("✨")
      nombre_de_annotation = nombre.to_s.delete("✨") 
      annotation_class = Object.const_get(nombre_de_annotation) # encuentro una constante con el nombre que le paso, esa cte va a ser la clase
      annotation = annotation_class.new(*args, &bloque) # para cada annotation tengo una clase

      if $annotation_pendiente.nil?
        $annotation_pendiente = [] # global
      end
        $annotation_pendiente << annotation
    else
      super
    end
  end
end

class Class
  def inherited(clase) # inherited es un hook que se dispara cada vez que se define una clase
    if $annotation_pendiente && !$annotation_pendiente.empty?
      clase.instance_variable_set(:@annotations, $annotation_pendiente) # le asigno como variable, las annotations que fui consiguiendo
      $annotation_pendiente = [] # lo reseto porque las que habian eran para la primer clase que encuentre
    end
    #super
  end
end

✨Label✨("estudiante")
class Alumno
  attr_reader :nombre
  
  def initialize(nombre)
    @nombre = nombre
  end
end

unAlumno = Alumno.new("gonzalo")
Document.serialize(unAlumno).xml

# class Estado
#   attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
#   def initialize(finales_rendidos, materias_aprobadas, es_regular)
#     @finales_rendidos = finales_rendidos
#     @es_regular = es_regular
#     @materias_aprobadas = materias_aprobadas
#   end
# end

# unEstado = Estado.new(3, 5, true)

# class Alumno
#   attr_reader :nombre, :legajo, :estado, :telefono
#   def initialize(nombre, legajo, telefono, estado) # notar que telefono no le pongo un getter (el attr_reader le da el getter al atributo)
#     @nombre = nombre
#     @legajo = legajo
#     @telefono = telefono
#     @estado = estado
#   end
# end

# unAlumno = Alumno.new("Matias", "123456-8", "1234567890", unEstado)

# doc = Document.new do
#   alumno nombre: "Matias", legajo: "123456-7" do
#     telefono { "1234567890" }
#   end
# end

# Document.serialize(unAlumno).xml
#docXML = doc.xml
#puts doc


# documento = Document.new do
# 	alumno nombre: "Matias", legajo: "123456-7" do
# 		telefono { "1234567890" }
#     estado es_regular: true do
#       finales_rendidos do
#         rendido { 20 }
#       end
#       materias_aprobadas { 5 }
#     end
# 	end
# end

# documento.xml