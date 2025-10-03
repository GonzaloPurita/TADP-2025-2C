module ClassNameChanger
  def setClassName(newName)
    @newName = newName.downcase
    nil
  end

  def getClassName()
    if @newName.nil?
      @wrappedObj.class.name.downcase
    else
      @newName.downcase
    end
  end
end

module AttributeNameChanger
  def changeAttributeName(attrToChange, newName)
    # modifiedAttributeValueHashMap.keys -> [[oldName, newName]]
    @modifiedAttributeValueHashMap.keys.each do |originalAttr, modified|
      # buscas la key que matchea con el nombre viejo
      if originalAttr == attrToChange
        # guardas el value y eliminas la entrada del diccionario
        value = @modifiedAttributeValueHashMap.delete([originalAttr, modified])
        @modifiedAttributeValueHashMap.store([attrToChange, newName], value)
      end
    end
  end
end

module AttributeIgnorer
  def ignoreAttribute(attrToIgnore)
    @modifiedAttributeValueHashMap.keys.each do |originalAttr, modified|
      if originalAttr == attrToIgnore
        @modifiedAttributeValueHashMap.delete([attrToIgnore, modified])
      end
    end
  end
end

module AttributeValueChanger
  def changeAttributeValue(attrToChange, newValue)
    @modifiedAttributeValueHashMap.keys.each do |originalAttr, modified|
      if originalAttr == attrToChange
        @modifiedAttributeValueHashMap.store([attrToChange, modified], newValue)
      end
    end
  end
end

module ClassIgnorer
  def ignore?(object)
    annotations = object.class.instance_variable_get(:@class_annotations) || []
    ignore = annotations.find { |ann| ann.is_a?(Ignore) }
    if ignore.nil?
      false
    else
      true
    end
  end
end


class Wrapper
    include ClassNameChanger
    include AttributeNameChanger
    include AttributeIgnorer
    include ClassIgnorer
    include AttributeValueChanger


    def initialize(object)
      @wrappedObj = object
      @modifiedAttributeValueHashMap = {}

      @wrappedObj.instance_variables.each do |symbol|
        attr_name = symbol.to_s.delete_prefix("@")  # convierte :@name → "name"
        if @wrappedObj.respond_to?(attr_name)
          value = @wrappedObj.send(attr_name)

          # Si la clase del atributo se ignora no lo agrego
          @modifiedAttributeValueHashMap[[attr_name, attr_name]] = value unless ignore?(value)
        end
      end
    end

    def getAttributesAndValues
      @modifiedAttributeValueHashMap.map do |(og_name, name), value|
        [name, value]
      end.to_h
    end

    def isIgnored
      ignore?(@wrappedObj)
    end

end

  def self.verifyUniqueNameAttributes(attributesNames)
    newNames = attributesNames.map { |name| name }
    raise "Annotations duplicadas encontradas" if newNames.uniq.size != newNames.size
  end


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

# TODO 3/10
# - Caso donde el atributo estado de alumno no tiene label pero la clase Estado tiene label, se queda con el nombre del atributo de alumno en vez de con el nuevo nombre de la clase estado (situacion)
# - Custom
# - Modificar lógica de annotations para que usen al wrapper
# - Apply annotations en el initialize 