require_relative 'main'
require_relative 'dominio'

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

    #COMIENZO PUNTO 2
    def serializar(objeto)        
        #@tagActual = Tag.with_label(@nombreClase)
        nombre_clase = objeto.class.name.downcase
        
        metodos = objeto.class.instance_methods(false)
        metodosConGetter = []

        metodos.each do |metodo|
            if objeto.respond_to?(metodo)
                metodosConGetter << metodo
            end
        end

        instance_eval do
            send(nombre_clase) do
                metodosConGetter.each do |simbolo| #no es tratado como un bloque aca, sino que prioriza el each
                    retorno = objeto.public_send(simbolo) #obtengo el dato desde el getter del objeto
                    if PRIMITIVAS.any? {|t| retorno.is_a?(t)}
                        #puts "Retorno.. #{retorno} y simbolo #{simbolo}"
                        instance_eval { send(simbolo) {retorno}}
                    else #es una clase
                        instance_eval { send(simbolo) {serializar(retorno)}}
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
        puts xml
    end
    #FIN PUNTO 2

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

#puts documento.xml

unEstado = Estado.new(3, 5, true)
unAlumno = Alumno.new("Matias","123456-8", "1234567890", unEstado)

documento.serialize(unAlumno)




#comienzo pto 3

# Excepciones
class AnnotationError < StandardError; end
class UnknownAnnotation < AnnotationError; end
class BadAnnotationArguments < AnnotationError; end

$annotations = []

module Annotations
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
        puts "Clase #{base} instanciada correctamente"
      rescue ArgumentError => e
        raise BadAnnotationArguments, "No se pudo instanciar #{base}: #{e.message}"
      end

      #guardo para inspección
      #$annotations << { name: base, instance: instance }
      return nil
    end
    super
  end

  def respond_to_missing?(name, include_private = false)
    s = name.to_s
    (s.start_with?("✨") && s.end_with?("✨")) || super
  end
end

Object.prepend(Annotations)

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

