# frozen_string_literal: false
require "core_assertions"

module REXMLTests
  class TestNamespace < Test::Unit::TestCase
    include Test::Unit::CoreAssertions
    include Helper::Fixture
    include REXML

    def test_xml_namespace
      xml = <<-XML
<?xml version="1.0" encoding="UTF-8"?>
<root xmlns:xml="http://www.w3.org/XML/1998/namespace" />
XML
      document = Document.new(xml)
      assert_equal("http://www.w3.org/XML/1998/namespace",
                   document.root.namespace("xml"))
    end

    def test_deep_element_namespace_no_stack_error
      nodes = build_deep_nodes(5000)
      assert_equal("one", nodes[9].namespace)
      assert_equal("two", nodes.last.namespace)
      assert_equal({"xmlns" => "two"}, nodes.last._calculate_namespaces({}, {}))
    end

    def test_deep_element_namespace_linear
      nodes = build_deep_nodes(3000)
      assert_linear_performance([30, 100, 300, 1000, 3000], rehearsal: 10) do |depth|
        nodes[depth].namespace
      end
    end

    def test_deep_element_namespace_with_cache_linear
      nodes = build_deep_nodes(3000)
      assert_linear_performance([30, 100, 300, 1000, 3000], rehearsal: 10) do |depth|
        cache_hash = {}
        attlist_mappings = {}
        0.step(depth, 10) {|d| nodes[d]._calculate_namespaces(cache_hash, attlist_mappings) }
        depth.times.reverse_each {|d| nodes[d]._calculate_namespaces(cache_hash, attlist_mappings) }
      end
    end

    private

    # Overrides xmlns at depth 10 so that namespace lookup of a deep node is
    # resolved by a non-root ancestor.
    def build_deep_nodes(max_depth)
      xml = <<~XML
        <root xmlns="one">#{'<a>' * 9}<a xmlns="two">#{'<a>' * (max_depth - 10)}#{'</a>' * max_depth}</root>
      XML
      doc = Document.new(xml)
      nodes = [doc.root]
      nodes << nodes.last.first while nodes.last.first
      nodes
    end
  end
end
