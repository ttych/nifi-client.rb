# frozen_string_literal: true

require_relative 'lib/nifi/client/version'

Gem::Specification.new do |spec|
  spec.name = 'nifi-client'
  spec.version = Nifi::Client::VERSION
  spec.authors = ['Thomas Tych']
  spec.email = ['thomas.tych@gmail.com']

  spec.summary = 'Apache Nifi::Client library'
  spec.homepage = 'https://gitlab.com/ttych/nifi-client.rb'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.2.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['rubygems_mfa_required'] = 'true'
  # spec.metadata["changelog_uri"] = "#{spec.homepage}/CHANGELOG.md"

  # spec.metadata["allowed_push_host"] = ""

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore test/ .gitlab-ci.yml .rubocop.yml])
    end
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_development_dependency 'bump', '~> 0.10.0'
  spec.add_development_dependency 'byebug', '~> 13.0'
  spec.add_development_dependency 'irb', '~> 1.17'
  spec.add_development_dependency 'minitest', '~> 6.0', '>= 6.0.2'
  spec.add_development_dependency 'minitest-focus', '~> 1.4', '>= 1.4.1'
  spec.add_development_dependency 'rake', '~> 13.3', '>= 13.3.1'
  spec.add_development_dependency 'rubocop', '~> 1.86'
  spec.add_development_dependency 'rubocop-minitest', '~> 0.39', '>= 0.39.1'
  spec.add_development_dependency 'rubocop-rake', '~> 0.7', '>= 0.7.1'
  spec.add_development_dependency 'simplecov', '~> 0.22'

  spec.add_dependency 'clamp', '~> 1.5', '>= 1.5.2'
  spec.add_dependency 'logger', '~> 1.7'
  spec.add_dependency 'terminal-table', '~> 4.0'
end
