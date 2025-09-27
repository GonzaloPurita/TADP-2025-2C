require_relative 'annotationFactory.rb'


class AnnotationAssociator

  def self.addAnnotationsToClass(context)
    context.instance_variable_set(:@class_annotations, [])
    context.instance_variable_set(:@method_annotations, {})
    
    if AnnotationFactory.pendientes && !AnnotationFactory.pendientes.empty?
      AnnotationFactory.pendientes.each do |ann|
        if (!ann.class_annotation?)
          AnnotationFactory.resetPendientes
          raise "Error: #{ann.class.name} no es una anotación de clase"
        end
      end
      
      context.instance_variable_set(:@class_annotations, AnnotationFactory.pendientes.dup) # dup Copia para no usar el mismo espacio de memoria 
      AnnotationFactory.resetPendientes
    end
  end

  def self.addAnnotationsToMethods(*addedGetters, context)
    if AnnotationFactory.pendientes && !AnnotationFactory.pendientes.empty?
      met_annotations = context.instance_variable_get(:@method_annotations) || {}
      
      addedGetters.each do |getter|
        met_annotations[getter] = AnnotationFactory.pendientes.dup
      end
      
      context.instance_variable_set(:@method_annotations, met_annotations)
      puts 'Aca se muestra cada annotation que se guarda'
      puts "#{met_annotations.inspect} \n #{context}"
      AnnotationFactory.resetPendientes
    end
  end

end