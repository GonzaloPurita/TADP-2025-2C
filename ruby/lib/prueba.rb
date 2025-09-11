class Document
  attr_reader :label, :atributos, :hijos, :contenido

  def initialize(label=nil, atributos=nil, &tags)
    @label = label
    @atributos = atributos
    @hijos = []
    
    @contenido = instance_eval(&tags) if tags
  end

  def method_missing(label, *args, &block)
    puts label
    hijo = Document.new(label, args[0], &block)
    @hijos << hijo
  end
  

  def xml()
    if atributos.is_a?(Hash) && !atributos.empty?
      attrs = atributos.map { |k,v| "#{k} = #{v}" }.join(" ")
      puts "<#{label} #{attrs}>"
    else
      puts "<#{label}>" if label 
      puts contenido if contenido && hijos.empty?
    end

    hijos.each do |hijo|
     
      hijo.xml()
    end
    puts "</#{label}>"
  end
end

documento = Document.new do
	alumno nombre: "Matias" , legajo: "123456-7" do
		telefono { "1234567890" }
    estado es_regular: true do
      finales_rendidos { 3 }
      materias_aprobadas { 5 }
    end
	end
end

documento.xml