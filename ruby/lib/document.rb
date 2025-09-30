require_relative 'main'

$annotations = []
$pending_annotations = []

class Document
    #COMIENZO PUNTO 1
    attr_reader :pilaTags, :tagRaiz
    PRIMITIVAS = [String, Numeric, TrueClass, FalseClass, NilClass].freeze

    def initialize(&bloque)
        @pilaTags = []
        @tagsPadre = []
        instance_eval(&bloque) if bloque
    end
    
    def method_missing(nombre,*args,&bloque)
        @tagActual = Tag.with_label(nombre.to_s)

        if args.any? #si llega algo con argumentos
            args.each do |arg|
                if arg.is_a?(Hash) #un hash es un conjunto de pares clave-valor 
                    arg.each do |clave, valor|
                        @tagActual.with_attribute(clave.to_s, valor.to_s)
                    end
                else
                    @tagActual.with_child(arg)
                end
            end
        end

        if @pilaTags.empty? #esto me sirve para ir armando el arbol
            @tagRaiz = @tagActual
        else
            @pilaTags.last.with_child(@tagActual)
        end

        if bloque #si llega algo con bloque
            @pilaTags.push(@tagActual) #voy apilando los tags creados para asignarle el hijo al correcto
            res = instance_eval(&bloque) #voy evaluando y tratando los distintos tipos de bloque que pueden aparecen
            if PRIMITIVAS.any? { |t| res.is_a?(t) } #si res es una primitiva
                @tagActual.with_child(res)
            end
            @pilaTags.pop #para ir manteniendo el tag padre correcto
        end
        self
    end

    def respond_to_missing?(*)
        true
    end

    def xml
        tagRaiz.xml
    end

    #FIN PUNTO 1

    #HELPERS PTO 3:
    def label_for_class(klass)
      $annotations
        .reverse                                  
        .select { |a| a[:kind] == :class && a[:target] == klass }
        .flat_map { |a| a[:annotations] }
        .find { |ann| ann.is_a?(::Label) }
        &.nombre
    end

    def label_for_method(klass, method_name) #encuentra la ultima etiqueta asociada al metodo
      $annotations
        .reverse
        .select { |a|
          a[:target] == klass &&
          (
            (a[:kind] == :instance_method && a[:name] == method_name) ||
            ([:attr_reader, :attr_accessor].include?(a[:kind]) && Array(a[:name]).include?(method_name))
          )
        }
        .flat_map { |a| a[:annotations] }
        .find { |ann| ann.is_a?(Label) }
        &.nombre
    end

    def ignored_class?(klass) #si la clase tiene asociada alguna etiqueta Ignore
      $annotations.reverse.any? { |a|
        a[:kind] == :class && a[:target] == klass &&
        a[:annotations].any? { |ann| ann.is_a?(Ignore) }
      }
    end

    def ignored_method?(klass, method_name) #si el metodo tiene asociada alguna etiqueta Ignore 
      $annotations.reverse.any? { |a|
        a[:target] == klass &&
        (
          (a[:kind] == :instance_method && a[:name] == method_name) ||
          ([:attr_reader, :attr_accessor].include?(a[:kind]) && Array(a[:name]).include?(method_name))
        ) &&
        a[:annotations].any? { |ann| ann.is_a?(Ignore) }
      }
    end

    def inline_class?(klass)
      $annotations.reverse.any? { |a|
        a[:kind] == :class && a[:target] == klass &&
        a[:annotations].any? { |ann| ann.is_a?(Inline) }
      }
    end

    def inline_proc_for_method(klass, method_name)
      assoc = $annotations.reverse.find { |a|
        a[:target] == klass &&
        (
          (a[:kind] == :instance_method && a[:name] == method_name) ||
          ([:attr_reader, :attr_accessor].include?(a[:kind]) && Array(a[:name]).include?(method_name))
        ) &&
        a[:annotations].any? { |ann| ann.is_a?(Inline) }
      }
      return nil unless assoc
      assoc[:annotations].find { |ann| ann.is_a?(Inline) }.proc
    end

    def custom_class?(klass)
      $annotations.reverse.any? { |a|
        a[:kind] == :class && a[:target] == klass &&
        a[:annotations].any? { |ann| ann.is_a?(Custom) }
      }
    end

    def custom_block_for_class(klass)
      assoc = $annotations.reverse.find { |a|
        a[:kind] == :class && a[:target] == klass &&
        a[:annotations].any? { |ann| ann.is_a?(Custom) }
      }
      return nil unless assoc
      assoc[:annotations].find { |ann| ann.is_a?(Custom)}.proc
    end

    def custom_method?(klass, method_name) #si el metodo tiene asociada alguna etiqueta Custom 
      $annotations.reverse.any? { |a|
        a[:target] == klass &&
        (
          (a[:kind] == :instance_method && a[:name] == method_name) ||
          ([:attr_reader, :attr_accessor].include?(a[:kind]) && Array(a[:name]).include?(method_name))
        ) &&
        a[:annotations].any? { |ann| ann.is_a?(Custom) }
      }
    end


    #COMIENZO PUNTO 2
    def serializar(objeto)        
        if inline_class?(objeto.class)
          raise InlineNotAllowedOnClass, "Inline no está permitido en clases (#{objeto.class})"
        end
        #nombre_clase = objeto.class.name.downcase
        etiqueta_clase = label_for_class(objeto.class) || objeto.class.name.downcase
      
        metodos = objeto.class.instance_methods(false)
        metodosConGetter = []

        metodos.each do |metodo|
            if objeto.respond_to?(metodo)
                metodosConGetter << metodo
            end
        end

        instance_eval do
            send(etiqueta_clase) do #empiezo a serializar con la etiqueta de la clase como tag raiz
                metodosConGetter.each do |metodo| #no es tratado como un bloque aca, sino que prioriza el each
                  if custom_method?(objeto.class, metodo)
                    raise CustomNotAllowedOnMethod, "Custom no está permitido en metodos (#{metodo})"                                         
                  elsif !ignored_method?(objeto.class,metodo) #lo trato si no es un metodo ignorado
                      etiqueta_attr = label_for_method(objeto.class, metodo) || metodo #TODO: || metodo nose si esta ok, revisar
                      retorno = objeto.public_send(metodo) #obtengo el dato desde el getter del objeto
                      
                      
                      #puts "[#{objeto.class}##{metodo}] -> retorno=#{retorno.inspect} (#{retorno.class})"

                      proc_inline = inline_proc_for_method(objeto.class, metodo)
                      
                      if proc_inline
                        valor = proc_inline.call(retorno)
                        if PRIMITIVAS.any? { |t| valor.is_a?(t)}
                          instance_eval {send(etiqueta_attr) {valor}}
                        else
                          raise InlineNotRepresentable, "Inline de #{objeto.class}##{metodo} no devolvió un tipo representable"
                        end
                      elsif PRIMITIVAS.any? {|t| retorno.is_a?(t)}
                          #puts "Retorno.. #{retorno} y simbolo #{simbolo}"
                          instance_eval { send(etiqueta_attr) {retorno}}                      
                      else #es una clase
                        if !ignored_class?(retorno.class) #verifico si no es una clase ignorada
                          if custom_class?(retorno.class)
                            custom_block = custom_block_for_class(retorno.class)
                            #puts "[#{objeto.class}##{metodo}] -> retorno=#{retorno.inspect} (#{retorno.class})"
                            #puts "retorno .. #{retorno}"
                            instance_eval{send(etiqueta_attr) {instance_exec(retorno,&custom_block)}} #con instance exec ejecuto el bloque custom_proc en el contexto del Document (este pasa a ser self), pasandole retorno como argumento
                          elsif !inline_class?(retorno.class)
                            instance_eval { send(etiqueta_attr) {serializar(retorno)}}
                          else
                            puts "Clase #{retorno.class} definida como Inline, es invalido" #lanzar excepcion
                            raise InlineNotAllowedOnClass, "Inline no está permitido en clases (#{retorno.class})"
                          end
                        end
                      end
                  end
                end  
            end
        end
  
        #puts metodosConGetter.inspect
        self
    end

    def serialize(objeto)
        @pilaTags.clear
        @tagRaiz = nil
        serializar(objeto)
        xml
    end
    #FIN PUNTO 2
end

#comienzo pto 3

# EXCEPCIONES

class AnnotationError < StandardError; end
class UnknownAnnotation < AnnotationError; end
class BadAnnotationArguments < AnnotationError; end

class InlineNotAllowedOnClass < StandardError; end
class InlineNotRepresentable < StandardError; end

class CustomNotAllowedOnMethod < StandardError; end

#MIXIN PARA ETIQUETAS CON ESTRELLITA
module Annotations #mixin para agregar en la clase OBJECT y que todo el mundo pueda entrar a este method missing ante un llamado a algo que no existe
  def method_missing(name, *args, &block)
    s = name.to_s
    if s.start_with?("✨") && s.end_with?("✨")
      base = s.delete("✨")

      #busco la clase
      begin
        klass = Object.const_get(base)
      rescue NameError
        raise UnknownAnnotation, "No existe la clase de annotation: #{base}"
      end

      #instancio con args y block
      begin
        instance = klass.new(*args, &block)
        $pending_annotations << instance #guardo las anotaciones que se van declarando
        #puts "Clase #{base} instanciada correctamente con instancia #{instance}"
      rescue ArgumentError => e
        raise BadAnnotationArguments, "No se pudo instanciar #{base}: #{e.message}"
      end

      #guardo para inspección
      #$annotations << { name: base, instance: instance }
      return nil
    end
  end

  def respond_to_missing?(name, include_private = false)
    s = name.to_s
    (s.start_with?("✨") && s.end_with?("✨")) || super
  end
end

Object.prepend(Annotations) #coloco el mixin en la clase object


#HOOKS:

class Class #abro la clase class para overridear el inherited y cada vez que se instancie una clase entonces la asocio a la anotacion que tuvo arriba
  def inherited(subclass) #una vez que se declara la clase me fijo si hay anotaciones pendientes
    if !$pending_annotations.empty?  
      $annotations << { target: subclass, kind: :class, name: subclass.name, annotations: $pending_annotations.dup }
      $pending_annotations.clear     
    end
  end
end 

class Module #abro la clase module para overridear los metodos method_added, attr_reader, etc
  def method_added(method)
    unless Thread.current[:__in_attr__] #ignoro los metodos creados por attr...
      if !$pending_annotations.empty?
        $annotations << { target: self, kind: :instance_method, name: method, annotations: $pending_annotations.dup }
        $pending_annotations.clear
      end
    end
  end

  def singleton_method_added(name)
      if !$pending_annotations.empty?
      $annotations << { target: self, kind: :class_method, name: name, annotations: $pending_annotations.dup }
      $pending_annotations.clear
    end
  end

  alias_method :__orig_attr_reader__,   :attr_reader
  alias_method :__orig_attr_accessor__, :attr_accessor

  def attr_reader(*syms)
    Thread.current[:__in_attr__] = true #flag para que no entre en method_added
    if !$pending_annotations.empty?
      $annotations << { target: self, kind: :attr_reader, name: syms, annotations: $pending_annotations.dup }
      $pending_annotations.clear
    end
    __orig_attr_reader__(*syms)
  ensure
    Thread.current[:__in_attr__] = false
  end

  def attr_accessor(*syms)
    Thread.current[:__in_attr__] = true #flag para que no se dispare method_added
    if !$pending_annotations.empty?
      $annotations << { target: self, kind: :attr_accessor, name: syms, annotations: $pending_annotations.dup }
      $pending_annotations.clear
    end
    __orig_attr_accessor__(*syms)
  ensure
    Thread.current[:__in_attr__] = false
  end
end

#CLASES ETIQUETAS:

class Label
  attr_reader :nombre
  def initialize(nombre); @nombre = nombre; end
end

class Ignore 
  def initialize
  end
end

class Inline
  attr_reader :proc
  def initialize(&block)
    raise ArgumentError, "Inline requiere un bloque {|x| ... }" unless block
    @proc = block
  end
end

class Custom
  attr_reader :proc
  def initialize(&block)
    raise ArgumentError, "Custom requiere un bloque {|obj| ... }" unless block
    @proc = block
  end
end

#PRUEBAS:

class Alumno
  attr_reader :nombre, :legajo, :telefono

  ✨Label✨("situacion")
  attr_reader :estado

  def initialize(nombre, legajo, telefono, estado)
    @nombre = nombre
    @legajo = legajo
    @estado = estado
    @telefono = telefono
  end
end

✨Custom✨ do |estado|
  regular { estado.es_regular }
  pendientes { estado.materias_aprobadas - estado.finales_rendidos }
end
class Estado
  attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
  def initialize(finales_rendidos, materias_aprobadas, es_regular)
    @finales_rendidos = finales_rendidos
    @materias_aprobadas = materias_aprobadas
    @es_regular = es_regular
  end
end

# --- Instancias ---
estado = Estado.new(3, 5, true)
alumno = Alumno.new("Matias", "123456-7", "1234567890", estado)

# --- Serialización ---
doc = Document.new
puts doc.serialize(alumno)


=begin
class Alumno

  ✨Inline✨ {|campo| campo.upcase }
  attr_reader :nombre, :legajo
  def initialize(nombre, legajo, telefono, estado)
    @nombre = nombre
    @legajo = legajo
    @telefono = telefono
    @estado = estado
  end

  ✨Inline✨ {|estado| estado.es_regular }
  def estado
    @estado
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

# --- Instancias y serialización ---
un_estado = Estado.new(3, 5, true)
un_alumno = Alumno.new("Matias", "123456-7", "1234567890", un_estado)

puts Document.new.serialize(un_alumno)

=end

=begin
✨Label✨("estudiante")
class Alumno
  attr_reader :nombre, :legajo, :estado
  def initialize(nombre, legajo, telefono, estado)
    @nombre = nombre
    @legajo = legajo
    @telefono = telefono
    @estado = estado
  end

  ✨Ignore✨
  def telefono
    @telefono
  end
end

✨Inline✨
class Estado
  attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
  def initialize(finales_rendidos, materias_aprobadas, es_regular)
    @finales_rendidos = finales_rendidos
    @es_regular = es_regular
    @materias_aprobadas = materias_aprobadas
  end
end

unEstado = Estado.new(3, 5, true)
unAlumno = Alumno.new("Matias", "123456-7", "1234567890", unEstado)

puts Document.new.serialize(unAlumno)

=end


=begin

puts label_for_class(Alumno)           # => "estudiante"
puts label_for_method(Alumno, :telefono) # => "celular"
puts label_for_class(Estado)           # => "situacion"



# === Clases de prueba para annotations ===
class AnnClass;   def initialize; end; end
class AnnInst;    def initialize; end; end
class AnnClsMeth; def initialize; end; end
class AnnAttr;    def initialize; end; end

# === Uso ===
✨AnnClass✨
class Demo
  ✨AnnInst✨
  def foo; end

  ✨AnnClsMeth✨
  def self.bar; end

  ✨AnnAttr✨
  attr_reader :x

  ✨AnnAttr✨
  attr_accessor :y
end

require 'pp'
pp $annotations



=end

=begin
# DEFINICIONES DE PRUEBA:
# ===== Clases de annotation =====
class AnnotationAplicadaADocente; def initialize; end; end
class OtraAnnotationAplicadaADocente; def initialize; end; end
class EstaAnnotationAplicaANombreYLegajo; def initialize; end; end
class EstaAplicaACursoYTieneParametros
  attr_reader :n, :s
  def initialize(n, s); @n = n; @s = s; end
end
class YEstaOtraAlMetodEvaluarYRecibeUnBloque
  def initialize(&block)
    raise ArgumentError, "se requiere un bloque" unless block
    @proc = block
  end
end

✨AnnotationAplicadaADocente✨
✨OtraAnnotationAplicadaADocente✨

class Docente
  ✨EstaAnnotationAplicaANombreYLegajo✨
  attr_accessor :nombre, :legajo

  ✨EstaAplicaACursoYTieneParametros✨(42, "foo")
  attr_accessor :cursos
  attr_accessor :criterio

  ✨YEstaOtraAlMetodEvaluarYRecibeUnBloque✨ { puts "bloque de annotation ejecutable" }
  def evaluar
    self.cursos.map { |curso| curso.evaluar(self.criterio) }
  end
end



#=== Inspección rápida ===
require 'pp'
pp $annotations
=end

=begin

puts "=== Annotations instanciadas (simple) ==="
$annotations.each_with_index do |ann, i|
  puts "##{i+1} #{ann[:name]} -> instancia: #{ann[:instance].inspect}"
end



puts "=== Todas las annotations capturadas ==="
$annotations.each do |(nombre, args, block)|
  puts " nombre annotation: #{nombre}"
  puts " argumentos: #{args.inspect}" unless args.empty?
  puts " tiene bloque: #{!block.nil?}"
=end

