class Tag
  attr_reader :label, :attributes, :children

  def self.with_label(label)
    new(label)
  end

  def initialize(label)
    @label = label
    @attributes = {}
    @children = []
  end

  def with_label(label)
    @label = label
    self
  end

  def with_attribute(label, value)
    @attributes[label] = value
    self
  end

  def with_child(child)
    @children << child
    self
  end

  def xml(level=0)
    if children.empty?
      "#{"\t" * level}<#{label}#{xml_attributes}/>"
    else
      "#{"\t" * level}<#{label}#{xml_attributes}>\n#{xml_children(level + 1)}\n#{"\t" * level}</#{label}>"
    end
  end

  private

  def xml_children(level)
    self.children.map do |child|
      if child.is_a? Tag
        child.xml(level)
      else
        xml_value(child, level)
      end
    end.join("\n")
  end

  def xml_attributes
    self.attributes.map do |name, value|
      "#{name}=#{xml_value(value, 0)}"
    end.xml_join(' ')
  end

  def xml_value(value, level)
    "\t" * level + if value.is_a? String
      "\"#{value}\""
    else
      value.to_s
    end
  end
end

class Array
  def xml_join(separator)
    self.join(separator).instance_eval do
      if !empty?
        "#{separator}#{self}"
      else
        self
      end
    end
  end
end

class TagGenerator

  def initialize
    @current_tag = nil
    @root = nil
  end

  def createTag(&block)
    instance_eval(&block) if block
    @root
  end

  def serialize(object)
    nombre = object.class.name.downcase

    tag = Tag.with_label(nombre)

    object.instance_variables.each do |key|
      attr_name = key.to_s.delete('@')  # Quito el @ a todas los atributos
        
      if object.respond_to?(attr_name) # Consulto al objeto si responde al atributo (si tiene getter)
        value = object.send(attr_name)

        case value
          when String, Numeric, NilClass, TrueClass, FalseClass
            tag.with_attribute(attr_name, value)
          when Array 
            value.each { |child| tag.with_child(serialize(child))}
          else
            tag.with_child(serialize(value))
        end
      end
    end
    tag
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
end

class Document 
  attr_reader :root
  def initialize(object=nil, &block_definition)
    tagGenerator = TagGenerator.new
    
    if block_definition
      @root = tagGenerator.createTag(&block_definition)
    else 
      @root = tagGenerator.serialize(object)
    end
  end

  def xml()
    puts @root.xml
    @root.xml
  end

  def self.serialize(object)
    Document.new object
  end
end

