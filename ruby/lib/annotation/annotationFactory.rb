class AnnotationFactory
  @@pendientes = []

  def self.pendientes
    @@pendientes
  end

  def self.resetPendientes
    @@pendientes = []
  end
  
  def self.createAnnotation(annotation, *attr, &block)
    annotation_name = annotation.to_s.delete("✨")

    begin
      annotation_class = Object.const_get(annotation_name)
    rescue NameError => e
      raise "Annotation inexistente: " + annotation_name
    end
    
    # Crear la annotation
    annotation_instance = annotation_class.new(*attr, &block)
    @@pendientes << annotation_instance
  end
end