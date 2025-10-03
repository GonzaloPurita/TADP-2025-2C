require_relative '../lib/refactor'
require_relative '../lib/annotation/annotations'
require_relative '../lib/wrapper/wrapper'
require_relative '../lib/tag/tagGenerator'
require_relative '../lib/tag/tag'
require_relative '../lib/document'
require_relative '../lib/array'
require_relative '../lib/annotation/annotationFactory'
require_relative '../lib/annotation/annotationAssociator'

describe 'Test de creación de un Documento: ' do

  before do
    @document = Document.new() do
      alumno nombre: "Matias", legajo: "123456-7" do
        telefono { "1234567890" }
        estado es_regular: true do
          finales_rendidos { 3 }
          materias_aprobadas { 5 }
        end
      end
    end
  end

  it 'El primer tag es la raiz del documento' do
    tagRaiz = @document.root
    expect(tagRaiz.label).to eq("alumno")
    expect(tagRaiz.attributes[:nombre]).to eq("Matias")
    expect(tagRaiz.attributes[:legajo]).to eq("123456-7")
    expect(tagRaiz.attributes).to eq({nombre: "Matias", legajo: "123456-7"})
  end

  it 'Los hijos del tag raiz son los adecuados' do
    tagRaiz = @document.root
    expect(tagRaiz.children[0].label).to eq("telefono")
    expect(tagRaiz.children[1].label).to eq("estado")
    expect(tagRaiz.children.size).to eq(2)
  end

  it 'Los bloques que no son tags se cargan como hijos' do
    telefono = @document.root.children[0]
    finalesRendidos = @document.root.children[1].children[0]
    materiasAprobadas = @document.root.children[1].children[1]

    expect(telefono.children[0]).to eq("1234567890")
    expect(finalesRendidos.children[0]).to eq(3)
        expect(materiasAprobadas.children[0]).to eq(5)
  end
end

describe 'Al serializar un documento retorna lo esperado' do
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
  
  it 'Un documento se serializa correctamente de forma manual' do
    expect(documento_manual.xml).to eq("<alumno nombre=\"Matias\" legajo=\"123456-8\">\n\t<estado finales_rendidos=3 materias_aprobadas=5 es_regular=true/>\n</alumno>")
    expect(documento_automatico.xml).to eq("<alumno nombre=\"Matias\" legajo=\"123456-8\">\n\t<estado finales_rendidos=3 es_regular=true materias_aprobadas=5/>\n</alumno>")
  end
  
end


describe 'Label annotation Errores' do
  it 'dos atributos no pueden tener el mismo nombre' do
    class AlumnoPruebaLabel
      attr_reader :nombre, :telefono

      attr_reader :legajo, :estado

      def initialize(nombre, legajo, telefono, estado, dni)
        @nombre = nombre
        @legajo = legajo
        @telefono = telefono
        @estado = estado
        @dni = dni
      end

      ✨Label✨("telefono")
      def dni
        @dni
      end
    end

    unAlumno = AlumnoPruebaLabel.new("alumno", 123, 255, "Estado", 454) 

    expect {
        Document.serialize(unAlumno).xml
      }.to raise_error(RuntimeError, "Annotations duplicadas encontradas")
  end

  it 'no se puede poner más de una Label a un atributo' do
    class AlumnoPruebaLabel2
      ✨Label✨("NOMBRE")
      ✨Label✨("apodo")
      attr_reader :nombre

      def initialize(nombre)
        @nombre = nombre
      end
    end

    unAlumno = AlumnoPruebaLabel2.new("alumno") 
    
    expect(Document.serialize(unAlumno).xml).to eq("<alumnopruebalabel2 apodo=\"alumno\"/>")
  end

  it 'no se puede poner la anotacion label sin atributo "string"' do
    expect {
      ✨Label✨
      class AlumnoPruebaLabelSinAtributo
        attr_reader :nombre, :legajo, :estado
  
        def initialize(nombre, legajo, estado)
          @nombre = nombre
          @legajo = legajo
          @estado = estado
        end
      end
    }.to raise_error(RuntimeError, "Error: no se puede poner la anotacion label sin atributo")
  end

  it 'no se puede usar una anotacion inexistente a nivel de clase' do
    expect {
      ✨LabelDeClase✨("est")
      class AlumnoPruebaLabel3
        attr_reader :nombre, :legajo, :estado

        def initialize(nombre, legajo, estado)
          @nombre = nombre
          @legajo = legajo
          @estado = estado
        end
      end
    }.to raise_error(RuntimeError, "Annotation inexistente: LabelDeClase")
  end

  it 'no se puede usar una anotacion inexistente a nivel de metodo' do
    expect {
      class AlumnoPruebaLabel4
        ✨label✨("chau")
        attr_reader :nombre, :legajo, :estado

        def initialize(nombre, legajo, estado)
          @nombre = nombre
          @legajo = legajo
          @estado = estado
        end
      end
    }.to raise_error(RuntimeError, "Annotation inexistente: label")
  end

end

describe 'Label tests' do
  it 'Label de clase' do
    ✨Label✨("situacion")
    class EstadoLabel
      attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
      def initialize(finales_rendidos, materias_aprobadas, es_regular)
        @finales_rendidos = finales_rendidos
        @es_regular = es_regular
        @materias_aprobadas = materias_aprobadas
      end
    end
    
    unEstado = EstadoLabel.new(2, 3, "si")
    documento_automatico_estado = Document.serialize(unEstado)
    
    expect(documento_automatico_estado.xml).to eq("<situacion finales_rendidos=2 es_regular=\"si\" materias_aprobadas=3/>")
  end

  it 'Label de metodo' do
    ✨Label✨("estudiante")
    class AlumnoLabel
      attr_reader :nombre, :legajo
      def initialize(nombre, legajo, telefono)
        @nombre = nombre
        @legajo = legajo
        @telefono = telefono
      end

      ✨Label✨("celular")
      def telefono
        @telefono
      end
    end
    
    unAlumno = AlumnoLabel.new("gonza", "1234566", "123456689")
    documento_automatico_alumno = Document.serialize(unAlumno)
    
    expected_xml = "<estudiante nombre=\"gonza\" legajo=\"1234566\" celular=\"123456689\"/>"
    expect(documento_automatico_alumno.xml).to eq(expected_xml)
  end
end

describe 'Ignore tests' do
  ✨Ignore✨
  class AlumnoPruebaIgnore    
    attr_reader :nombre, :legajo, :estado
    def initialize(nombre, legajo, estado)
      @nombre = nombre
      @legajo = legajo
      @estado = estado
    end
  end
  
  alumnoIgnorado = AlumnoPruebaIgnore.new("alumno", 123, "holas") 
  documento_automatico = Document.serialize(alumnoIgnorado)

  it 'que la anotacion Ignore ignore en clase' do
    expect(documento_automatico.xml).to eq("")
  end

  class AlumnoPruebaIgnore2
      ✨Ignore✨
      attr_reader :nombre, :legajo, :estado
      def initialize(nombre, legajo, estado)
        @nombre = nombre
        @legajo = legajo
        @estado = estado
      end
  end
  
  alumnoIgnorado2 = AlumnoPruebaIgnore2.new("alumno", 123, "holas") 
  documento_automatico2 = Document.serialize(alumnoIgnorado2)

  it 'que la anotacion Ignore ignore en attr_reader' do
    expect(documento_automatico2.xml).to eq("<alumnopruebaignore2/>")
  end
  
end


describe 'Inline tests' do
  it 'falla al querer aplicar inline sin bloque' do
    expect{
      class AlumnoPruebaInline1
        ✨Inline✨
        attr_reader :nombre, :legajo, :estado
        def initialize(nombre, legajo, estado)
          @nombre = nombre
          @legajo = legajo
          @estado = estado
        end
      end
    }.to raise_error(RuntimeError, "Error: no se puede poner la anotacion inline sin bloque")
  end

  it 'falla al querer aplicar inline a una clase' do
    expect{
      ✨Inline✨ { |var| puts var }
      class AlumnoPruebaInline2  
        attr_reader :nombre, :legajo, :estado
        def initialize(nombre, legajo, estado)
          @nombre = nombre
          @legajo = legajo
          @estado = estado
        end
      end
    }.to raise_error(RuntimeError, "Error: Inline no es una anotación de clase")
  end

  it 'inline aplana estado por es regular como atributo' do
    class AlumnoPruebaInline3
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
    class EstadoPruebaInline3
      attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
      def initialize(finales_rendidos, materias_aprobadas, es_regular)
        @finales_rendidos = finales_rendidos
        @es_regular = es_regular
        @materias_aprobadas = materias_aprobadas
      end
    end
    estado = EstadoPruebaInline3.new(3,5,true)
    alumno = AlumnoPruebaInline3.new("nico", "214060-4", 112455614, estado)
    expect(
      Document.serialize(alumno).xml.strip #strip para sacar espacios ocultos
      ).to eq("<alumnopruebainline3 nombre=\"nico\" legajo=\"214060-4\" estado=true/>")
end

  describe 'Custom tests' do
    it 'hola' do
      class AlumnoTestLoco

        attr_reader :nombre, :legajo, :telefono

        ✨Label✨("situacion")
        attr_reader :estado

        def initialize(nombre, legajo, telefono, estado)
          @nombre = nombre
          @legajo = legajo
          @telefono = telefono
          @estado = estado
        end

      end
      
      
      ✨Custom✨ do |estado|
        regular { estado.es_regular }
        pendientes { estado.materias_aprobadas - estado.finales_rendidos }
      end
      # ✨Ignore✨
      class EstadoTestLoco
        attr_reader :finales_rendidos, :materias_aprobadas, :es_regular
        def initialize(finales_rendidos, materias_aprobadas, es_regular)
          @finales_rendidos = finales_rendidos
          @es_regular = es_regular
          @materias_aprobadas = materias_aprobadas
        end
      end

      alumno = AlumnoTestLoco.new("Matias", "123456-7", "1234567890", EstadoTestLoco.new(3, 5, true))
      expect(Document.serialize(alumno).xml).to eq("<alumnotestloco nombre=\"Matias\" legajo=\"123456-7\" telefono=\"1234567890\">\n\t<situacion>\n\t\t<regular>\n\t\t\ttrue\n\t\t</regular>\n\t\t<pendientes>\n\t\t\t2\n\t\t</pendientes>\n\t</situacion>\n</alumnotestloco>")
    
    end # it
  end # Describe pequeño
end # Describe grande

describe 'Test' do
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

  before do
    @person = Person.new("Juan", 30)
    @wrapped_person = Wrapper.new(@person)
  end

  it 'Al modificar el nombre de la clase o el nombre de un atributo se modifica' do
    @wrapped_person.setClassName("littlePerson")
    @wrapped_person.changeAttributeName("name", "nombre")
    @wrapped_person.changeAttributeName("name", "littleName")
    
    expect(@wrapped_person.getClassName).to eq("littleperson")

    attributesAndValues = @wrapped_person.getAttributesAndValues

    expect(attributesAndValues.has_key?("littleName")).to eq(true)
    expect(attributesAndValues.has_key?("name")).to eq(false)
    expect(attributesAndValues.has_key?("nombre")).to eq(false)
    expect(attributesAndValues.has_key?("age")).to eq(true)
  end

  it 'Al Ignorar ignora' do
    @wrapped_person.ignoreAttribute("name")

    attributesAndValues = @wrapped_person.getAttributesAndValues
    expect(attributesAndValues.has_key?("name")).to eq(false)
    expect(attributesAndValues.has_key?("age")).to eq(true)
  end

  it 'Al Ignorar luego de cambiar el nombre ignora' do
    @wrapped_person.changeAttributeName("name", "nombre")
    @wrapped_person.changeAttributeName("name", "nombrecito")
    @wrapped_person.ignoreAttribute("name")

    attributesAndValues = @wrapped_person.getAttributesAndValues
    expect(attributesAndValues.has_key?("name")).to eq(false)
    expect(attributesAndValues.has_key?("nombre")).to eq(false)
    expect(attributesAndValues.has_key?("nombrecito")).to eq(false)
    expect(attributesAndValues.has_key?("age")).to eq(true)
  end
  
  it 'Al cambiar el value lo cambia' do
    @wrapped_person.changeAttributeValue("name", "San Martin")
    @wrapped_person.changeAttributeValue("name", "Belgrano")

    attributesAndValues = @wrapped_person.getAttributesAndValues
    expect(attributesAndValues["name"]).to eq("Belgrano")
  end
end