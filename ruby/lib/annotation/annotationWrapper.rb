class AnnotationWrapper
  def self.getClassAnnotations(object)
    object.class.instance_variable_get(:@class_annotations) || []
  end

  def self.getCustomAnnotation(object)
    annotations = getClassAnnotations(object)
    custom = annotations.find { |ann| ann.is_a?(Custom) }
    custom
  end

  def self.getIgnoreAnnotation(object)
    annotations = getClassAnnotations(object)
    custom = annotations.find { |ann| ann.is_a?(Ignore) }
    custom
  end
  
  def self.getMethodsAnnotations(object)
    object.class.instance_variable_get(:@method_annotations) || {}
  end

  def self.getNameModifiedByAnnotations(object)
    classAnnotations = getClassAnnotations(object)
    
    # If class has Ignore Annotation returns nil
    return nil if classAnnotations.any? { |ann| ann.is_a?(Ignore) }
    
    annotationLabel = classAnnotations.reverse.find { |ann| ann.is_a?(Label) }
    name = annotationLabel ? annotationLabel.newLabel : object.class.name.downcase
    name
  end

  def self.verifyUniqueNameAttributes(attributesNames)
    newNames = attributesNames.map { |name| name }
    raise "Annotations duplicadas encontradas" if newNames.uniq.size != newNames.size
  end
  
  def self.deleteIgnored(tupleList)
    tupleList.filter do |attr_name, value| 
      !attr_name.nil? && !value.nil?
    end
  end

  def self.verifyUniqueNameAtributesFromTuples(modifiedAttributesByAnnotations) 
    newNames = modifiedAttributesByAnnotations.map { |attr_name, value| attr_name }
    raise "Annotations duplicadas encontradas" if newNames.uniq.size != newNames.size
  end

  def self.getAttributesModifiedByAnnotations(object)
    methodAnnotations = getMethodsAnnotations(object)
    attributesNames = object.instance_variables.map { |a| a.to_s.delete('@') }
    attributesNames = attributesNames.filter do |attr_name|
      object.respond_to?(attr_name)
    end
    
    modifiedAttributesByAnnotations = attributesNames.map do |attr_name|
      annotations = methodAnnotations[attr_name.to_sym] || []
      begin
        annotations.reduce([attr_name, object.send(attr_name)]) do |accumulated, annotation| 
        annotation.getAttributeModifiedByAnnotation(accumulated) unless annotation.is_a?(Custom)
      end
      rescue ProcessingIgnoredField
        [nil, nil]
      end
    end
    modifiedAttributesByAnnotations = self.deleteIgnored(modifiedAttributesByAnnotations)
    verifyUniqueNameAtributesFromTuples(modifiedAttributesByAnnotations)
    # [ |attr_name, value| ]
    modifiedAttributesByAnnotations
  end
end
