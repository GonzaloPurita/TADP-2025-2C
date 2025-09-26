require_relative './tag'
require_relative '../annotation/annotationManager'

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

  def createTag(context=nil, &block)
    if context.nil?
      instance_eval(&block) if block
    else
      instance_exec(context, &block)
    end
    @root
  end

  def hasCustomAnnotation(clazz)
    AnnotationManager.getClassAnnotations(clazz).any? do |ann|
      ann.is_a?(Custom)
    end
  end

  def serializeWhenCustom(object)
    isClassAndhasCustomAnnotation = object.is_a?(Object) && hasCustomAnnotation(object)
    case isClassAndhasCustomAnnotation
    when true
      customAnnotation = AnnotationManager.getClassAnnotations(object).find do |ann|
        ann.is_a?(Custom)
      end
      customAnnotation.apply(object).root

    when false
      serialize(object)
    end
  end

  def serialize(object) 
    nameModifiedByAnnotations = AnnotationManager.getNameModifiedByAnnotations(object)
    return nil if nameModifiedByAnnotations.nil?
    attributesModifiedByAnnotations = AnnotationManager.getAttributesModifiedByAnnotations(object)
    
    tag = Tag.with_label(nameModifiedByAnnotations)
    attributesModifiedByAnnotations.each do |attrName, value|
      case value
      when String, Numeric, NilClass, TrueClass, FalseClass
        tag.with_attribute(attrName, value)
      when Array 
        value.each { |child| tag.with_child(serialize(child))}
      else
        tag.with_child(serialize(value))
      end
    end
    tag
  end
end