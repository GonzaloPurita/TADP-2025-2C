require_relative './tag/tagGenerator.rb'

class Document 
  attr_reader :root
  def initialize(object=nil, &block_definition)
    tagGenerator = TagGenerator.new
    if block_definition #&& object.nil?
      @root = tagGenerator.createTag(&block_definition)
    else 
      @root = tagGenerator.serialize(object)
    end
  end

  def xml()
    if @root
      puts @root.xml
      @root.xml
    else
      ""
    end
  end

  def self.serialize(object)
    Document.new object
  end
end