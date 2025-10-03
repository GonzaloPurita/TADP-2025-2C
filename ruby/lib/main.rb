require_relative './annotation/annotations'
require_relative './tag/tagGenerator'
require_relative './tag/tag'
require_relative 'document'
require_relative 'array'
require_relative './annotation/annotationFactory'
require_relative './annotation/annotationAssociator'

# Main
def method_missing(annotation, *attr, &block)
  if annotation.to_s.start_with?("✨") && annotation.to_s.end_with?("✨")
    AnnotationFactory.createAnnotation(annotation, *attr, &block)
  else
    super
  end
end

module ClassAnnotationMethods
  def inherited(context)
    AnnotationAssociator.addAnnotationsToClass(context)
    super
  end

  def attr_reader(*attributes)
    AnnotationAssociator.addAnnotationsToMethods(*attributes, self)
    super
  end

  def attr_accessor(*attributes)
    AnnotationAssociator.addAnnotationsToMethods(*attributes, self)
    super
  end

  def method_added(method)
    AnnotationAssociator.addAnnotationsToMethods(method, self)
    super
  end
end

class Class
  # El módulo se mete entre la clase y su superclase en la cadena de lookup.
  # Class → ClassAnnotationMethods → Module → ...
  prepend ClassAnnotationMethods
end