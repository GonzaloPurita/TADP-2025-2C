require_relative './tag'
require_relative '../annotation/AnnotationManager.rb'

class TagGenerator
  def initialize
    @current_tag = nil
    @root = nil
  end

  def method_missing(symbol, *args, &block)
    tag = Tag.with_label(symbol.to_s)

    if args.first
      args.first.each do |clave, valor| 
        tag.with_attribute(clave, valor)
      end
    end

    @root ||= tag

    if @current_tag
      @current_tag.with_child(tag)
    end

    if block
      prev = @current_tag
      @current_tag = tag

      result = instance_eval(&block)

      if result && !result.is_a?(Tag)
        tag.with_child(result)
      end
      @current_tag = prev
    end

    tag
  end

  def createTag(&block)
    instance_eval(&block) if block
    @root
  end

  def serialize(object) 
    nameModifiedByAnnotations = AnnotationManager.getNameModifiedByAnnotations(object)
    return nil if nameModifiedByAnnotations.nil?
    tag = Tag.with_label(nameModifiedByAnnotations)
    
    attributesModifiedByAnnotations = AnnotationManager.getAttributesModifiedByAnnotations(object)

    attributesModifiedByAnnotations.each do |originalName, labelName|
        value = object.send(originalName)
        case value
          when String, Numeric, NilClass, TrueClass, FalseClass
            tag.with_attribute(labelName, value)
          when Array 
            value.each { |child| tag.with_child(serialize(child))}
          else
            tag.with_child(serialize(value))
      end
    end
    tag
  end
end