# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2019-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'minitest/autorun'
require_relative '../lib/alterin'
require_relative '../lib/alterout'
require_relative '../lib/unpiercable'
require_relative '../lib/veil'

# Keyword argument forwarding through decorators.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2019-2026 Yegor Bugayenko
# License:: MIT
class KeywordsTest < Minitest::Test
  class Origin
    def fetch(id:)
      id
    end

    def mixed(data, id:)
      [data, id]
    end

    def yields(value:)
      yield(number: value)
    end

    def positional(data)
      data
    end
  end

  def test_veil_keywords
    assert_equal(42, Veil.new(Origin.new).fetch(id: 42))
  end

  def test_unpiercable_keywords
    assert_equal(42, Unpiercable.new(Origin.new).fetch(id: 42))
  end

  def test_alterin_keywords
    assert_equal(42, AlterIn.new(Origin.new).fetch(id: 42))
  end

  def test_alterout_keywords
    assert_equal(43, AlterOut.new(Origin.new, fetch: proc { |value| value + 1 }).fetch(id: 42))
  end

  def test_alterin_transforms_keywords
    veil = AlterIn.new(Origin.new, mixed: proc { |data, kw| [data.merge(extra: true), { id: kw.fetch(:id) + 1 }] })
    assert_equal([{ id: 1, extra: true }, 43], veil.mixed({ id: 1 }, id: 42))
  end

  def test_alterin_transforms_positional_hash
    veil = AlterIn.new(Origin.new, positional: proc { |data| [data.first.merge(extra: true)] })
    assert_equal({ id: 42, extra: true }, veil.positional({ id: 42 }))
  end

  def test_alterin_passes_basic_object
    value = BasicObject.new
    assert_same(value, AlterIn.new(Origin.new).positional(value))
  end

  def test_alterin_consumes_keywords_into_basic_object
    value = BasicObject.new
    veil = AlterIn.new(Origin.new, positional: proc { |_kw| [value] })
    assert_same(value, veil.positional(id: 42))
  end

  def test_mixed_arguments
    [Veil, Unpiercable, AlterIn, AlterOut].each do |decorator|
      assert_equal([{ id: 1 }, 42], decorator.new(Origin.new).mixed({ id: 1 }, id: 42))
    end
  end

  def test_keyword_block
    [Veil, Unpiercable, AlterIn, AlterOut].each do |decorator|
      assert_equal(43, decorator.new(Origin.new).yields(value: 42) { |number:| number + 1 })
    end
  end

  def test_predefined_keywords
    assert_equal(1, Veil.new(Origin.new, fetch: 1).fetch(id: 42))
    assert_equal(1, Unpiercable.new(Origin.new, fetch: 1).fetch(id: 42))
  end
end
