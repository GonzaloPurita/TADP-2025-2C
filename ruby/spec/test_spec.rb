

describe Prueba do
  let(:prueba) { Prueba.new }

  describe '# Punto 1 - Tag Generator' do
    it 'debería pasar este test' do
      expect(prueba.materia).to be :tadp
    end
  end
end