module ClassChanger
  def setClassName(newName)
    @newName = newName.downcase
  end

  def getClassName()
    if @newName.nil?
      @wrappedObj.class.name.downcase
    else
      @newName.downcase
    end
  end

  def ignore?(object)
    annotations = object.class.instance_variable_get(:@class_annotations) || []
    ignore = annotations.find { |ann| ann.is_a?(Ignore) }
    if ignore.nil?
      false
    else
      true
    end
  end

  def label?(object)
    annotations = object.class.instance_variable_get(:@class_annotations) || []
    label = annotations.find { |ann| ann.is_a?(Label) }
    if label.nil?
      nil
    else
      label.newLabel
    end
  end
  
  def custom?(object)
    annotations = object.class.instance_variable_get(:@class_annotations) || []
    custom = annotations.find { |ann| ann.is_a?(Custom) }
    if custom.nil?
      nil
    else
      custom
    end
  end
end

module AttributeChanger
  def changeAttributeName(attrToChange, newName) # Sirve para label en un atributo/metodo
    # modifiedAttributeValueHashMap.keys -> [[oldName, newName]]
    @modifiedAttributeValueHashMap.keys.each do |originalAttr, modified|
      # buscas la key que matchea con el nombre viejo
      if originalAttr.to_s == attrToChange.to_s
        # guardas el value y eliminas la entrada del diccionario
        value = @modifiedAttributeValueHashMap.delete([originalAttr, modified])
        @modifiedAttributeValueHashMap.store([attrToChange, newName], value)
      end
    end
  end
 
  def ignoreAttribute(attrToIgnore) # Sirve para el ignore de un atributo
    @modifiedAttributeValueHashMap.keys.each do |originalAttr, modified|
      if originalAttr.to_s == attrToIgnore.to_s
        @modifiedAttributeValueHashMap.delete([originalAttr, modified])
      end
    end
  end

  def changeAttributeValue(attrToChange, newValue) # Sirve para el inline
    @modifiedAttributeValueHashMap.keys.each do |originalAttr, modified|
      if originalAttr.to_s == attrToChange.to_s
        @modifiedAttributeValueHashMap.store([originalAttr, modified], newValue)
      end
    end
  end
end

class Wrapper #para tratar todas las anotaciones, es como el manager, carga los metodos del objeto y si en el medio hay que hacerles algo a los metodos como cambiarle el nombre de los atributos
    include ClassChanger
    include AttributeChanger

    def initialize(object)
      @wrappedObj = object
      @modifiedAttributeValueHashMap = {}

      @wrappedObj.instance_variables.each do |symbol|
        attr_name = symbol.to_s.delete_prefix("@")  # convierte :@name → "name"
        modified = attr_name
        if @wrappedObj.respond_to?(attr_name)
          value = @wrappedObj.send(attr_name)
          
          # Si la clase del atributo tiene label
          label = label?(value)
          modified = label unless label.nil?
          
          # Si la clase del atributo se ignora no lo agrego
          @modifiedAttributeValueHashMap[[attr_name, modified]] = value unless ignore?(value)
        end
      end

      classAnnotations = @wrappedObj.class.instance_variable_get(:@class_annotations) || []
      classAnnotations.each do |ann| ann.applyClass(self) end
        
      methodAnnotations = @wrappedObj.class.instance_variable_get(:@method_annotations) || {}
      methodAnnotations.each do |method, annotations| 
        annotations.each do |ann| 
          ann.applyMethod(self, method) 
        end
      end
    end

    def getAttributesAndValues
      @modifiedAttributeValueHashMap.map do |(og_name, name), value|
        [name, value]
      end.to_h
    end

    def getAttributes
      @modifiedAttributeValueHashMap.keys.map { |og_name, name| name }
    end

     def getOldAttributesAndValues
      @modifiedAttributeValueHashMap.map do |(og_name, name), value|
        [og_name, value]
      end.to_h
    end

    def isIgnored
      ignore?(@wrappedObj)
    end

    def hasCustom
      custom?(@wrappedObj)
    end

    def method_missing(method, *args, &block)
      attributesAndValues = self.getOldAttributesAndValues
      methodName = method.to_s
      
      if (attributesAndValues.has_key?(methodName))
        attributesAndValues[methodName]
      else (@wrappedObj.respond_to?(methodName))
        @wrappedObj.send(methodName, *args, &block)
      end
    end

    def verifyUniqueNameAttributes()
      newNames = self.getAttributes.map { |name| name }
      raise "Annotations duplicadas encontradas" if newNames.uniq.size != newNames.size
    end 
end