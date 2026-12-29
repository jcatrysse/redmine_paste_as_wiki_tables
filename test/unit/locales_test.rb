require File.expand_path('../test_helper', __dir__)

class LocalesTest < ActiveSupport::TestCase
  # Words that are not the term of Redmine, or not the term the other texts use
  OTHER_WORDS = {
    'nl' => /\b(je|ticket)\b/i,
    'fr' => /\b(ticket|problème)\b|\b(du|le) demande\b/i,
    'de' => /des Hauptticket /,
    'es' => /\b(el|del|al) petición/i
  }.freeze
  LOCALES = Dir[File.expand_path('../../config/locales/*.yml', __dir__)]

  def keys(hash, prefix = nil)
    hash.flat_map { |k, v| v.is_a?(Hash) ? keys(v, [prefix, k].compact.join('.')) : [[prefix, k].compact.join('.')] }
  end

  test 'every shipped locale has the keys of en' do
    reference = keys(YAML.load_file(LOCALES.find { |f| f.end_with?('/en.yml') }).values.first).sort
    LOCALES.each do |file|
      assert_equal reference, keys(YAML.load_file(file).values.first).sort, File.basename(file)
    end
  end

  OTHER_WORDS.each do |locale, words|
    define_method("test_#{locale}_uses_one_word_for_every_term") do
      assert_empty texts(locale).select { |_, text| text.match?(words) }
    end
  end

  private

  # Every text of this plugin in one language: { 'label_x' => 'X', 'label_y.one' => 'Y' }
  def texts(locale)
    flatten(YAML.load_file(File.expand_path("../../config/locales/#{locale}.yml", __dir__))[locale])
  end

  def flatten(tree, prefix = nil)
    tree.each_with_object({}) do |(key, value), all|
      path = [prefix, key].compact.join('.')
      value.is_a?(Hash) ? all.merge!(flatten(value, path)) : all[path] = value.to_s
    end
  end
end
