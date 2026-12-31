# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2019-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

# Decorator to modify method inputs.
#
# For more information read
# {README}[https://github.com/yegor256/veils/blob/master/README.md] file.
#
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2019-2026 Yegor Bugayenko
# License:: MIT
class AlterIn
  def initialize(origin, methods = {})
    @origin = origin
    @methods = methods
  end

  def to_s
    method_missing(:to_s)
  end

  def to_json(options = nil)
    return @origin.to_a.to_json(options) if @origin.is_a?(Array)
    method_missing(:to_json, options)
  end

  def method_missing(*args, &block)
    method = args[0]
    raise(StandardError, "Method #{method} is absent in #{@origin}") unless @origin.respond_to?(method)
    inputs = args[1..-1]
    last = inputs.last
    keywords =
      case last
      when Hash
        Hash.respond_to?(:ruby2_keywords_hash?) && Hash.ruby2_keywords_hash?(last)
      else
        false
      end
    if @methods.key?(method)
      inputs = @methods[method].call(inputs)
      if keywords
        case inputs.last
        when Hash
          inputs = inputs[0...-1] + [Hash.ruby2_keywords_hash(inputs.last)]
        end
      end
    end
    @origin.__send__(method, *inputs, &block)
  end

  ruby2_keywords(:method_missing) if respond_to?(:ruby2_keywords, true)

  def respond_to?(method, include_private = false)
    @origin.respond_to?(method, include_private) || @methods.key?(method)
  end

  def respond_to_missing?(_method, _include_private = false)
    true
  end
end
