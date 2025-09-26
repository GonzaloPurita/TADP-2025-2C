class AnnotationManager
  def self.getClassAnnotations(object)
    object.class.instance_variable_get(:@class_annotations) || []
  end
  
  def self.getMethodsAnnotations(object)
    object.class.instance_variable_get(:@method_annotations) || {}
  end

  def self.getNameModifiedByAnnotations(object)
    classAnnotations = getClassAnnotations(object)
    
    # If class has Ignore Annotation returns nil
    return nil if classAnnotations.any? { |ann| ann.is_a?(Ignore) }
    
    annotationLabel = classAnnotations.find { |ann| ann.is_a?(Label) }
    name = annotationLabel ? annotationLabel.newLabel : object.class.name.downcase
    name
  end

  def self.verifyUniqueNameAttributes(tuplaList)
    newNames = tuplaList.map { |originalName, labelName| labelName }
    raise "Annotations duplicadas encontradas" if newNames.uniq.size != newNames.size
  end

  def self.getAttributesModifiedByAnnotations(object)
    methodAnnotations = getMethodsAnnotations(object)
    attributesNames = object.instance_variables.map { |a| a.to_s.delete('@') }
    

    # Filtrar los que no tienen ignore
    notIgnoredAttributes = attributesNames.filter do |a|
      !(methodAnnotations[a.to_sym]&.any? { |annotation| annotation.is_a?(Ignore) }) # el & devuelve nil si el objeto es nil, sino es nil el objeto llama al metodo
    end # el & hace que si methodAnnotations[attr.to_sym] es nil devuelve nil 

    notIgnoredGettersNames = notIgnoredAttributes.filter do |attr_name|
      object.respond_to?(attr_name)
    end
    
    modifiedAttributesByLabel = notIgnoredGettersNames.map do |attr_name|
      anns = methodAnnotations[attr_name.to_sym] || []
      if anns.count { |a| a.is_a?(Label) } > 1
        raise "Error: no puedes ponerle mas de una Label annotation a un atributo"
      end
      label_ann = anns.find { |a| a.is_a?(Label) }
      name = label_ann ? label_ann.newLabel : attr_name
      [attr_name, name]
    end
    verifyUniqueNameAttributes(modifiedAttributesByLabel)
    modifiedAttributesByLabel
  end

  
end