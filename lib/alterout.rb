# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2019-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

# Decorator to modify method outputs.
#
# For more information read
# {README}[https://github.com/yegor256/veils/blob/master/README.md] file.
#
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2019-2026 Yegor Bugayenko
# License:: MIT
class AlterOut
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
    out = @origin.__send__(*args, &block)
    out = @methods[method].call(out) if @methods.key?(method)
    out
  end

  ruby2_keywords(:method_missing) if respond_to?(:ruby2_keywords, true)

  def respond_to?(method, include_private = false)
    @origin.respond_to?(method, include_private) || @methods.key?(method)
  end

  def respond_to_missing?(_method, _include_private = false)
    true
  end
end
