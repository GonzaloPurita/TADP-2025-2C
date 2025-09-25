require_relative 'annotationFactory.rb'


class AnnotationAssociator
  def self.addAnnotationsToMethods(*addedGetters, context)
    if AnnotationFactory.pendientes && !AnnotationFactory.pendientes.empty?
      met_annotations = context.instance_variable_get(:@method_annotations) || {}
      
      addedGetters.each do |getter|
        met_annotations[getter] = AnnotationFactory.pendientes.dup
      end
      
      context.instance_variable_set(:@method_annotations, met_annotations)
      AnnotationFactory.resetPendientes
    end
  end

  def self.addAnnotationsToClass(context)
    context.instance_variable_set(:@class_annotations, [])
    context.instance_variable_set(:@method_annotations, {})
    
    if AnnotationFactory.pendientes && !AnnotationFactory.pendientes.empty?
      context.instance_variable_set(:@class_annotations, AnnotationFactory.pendientes.dup) # dup Copia para no usar el mismo espacio de memoria 
      AnnotationFactory.resetPendientes
    end
  end
end