# A graph file may be plain JSON, gzipped (.json.gz) or bzip2-compressed (.json.bz2), and all give the same graph.
import MetropolizedForestRecom.AtlasIO as AIO

@testset "compressed graph JSON" begin
    plain = joinpath(testdir, "test_graphs", "4x4pct_2x2cnty.json")
    text = read(plain, String)
    node_data = Set(["county", "pct", "pop", "area", "border_length"])
    load(path) = BaseGraph(path, "pop", inc_node_data=node_data, area_col="area",
                           node_border_col="border_length", edge_perimeter_col="length")
    expected = load(plain)

    mktempdir() do dir
        for name in ("graph.json.gz", "graph.json.bz2", "GRAPH.JSON.gz")
            path = joinpath(dir, name)
            io = AIO.smartOpen(path, "w")
            write(io, text)
            close(io)
            @test read(path) != codeunits(text)          # it really is compressed
            graph = load(path)
            @test graph.num_nodes == expected.num_nodes
            @test graph.total_pop == expected.total_pop
            @test graph.node_attributes == expected.node_attributes
            @test graph.edge_attributes == expected.edge_attributes
            @test graph.simple_graph == expected.simple_graph
            @test MultiLevelGraph(path, "pop", ["county", "pct"], inc_node_data=node_data) isa MultiLevelGraph
        end

        # only JSON, and only the file that was named
        other = joinpath(dir, "graph.txt.gz")
        cp(joinpath(dir, "graph.json.gz"), other)
        @test_throws DomainError load(other)
        mkdir(joinpath(dir, "only_gz"))
        cp(joinpath(dir, "graph.json.gz"), joinpath(dir, "only_gz", "graph.json.gz"))
        @test_throws ArgumentError load(joinpath(dir, "only_gz", "graph.json"))
    end
end

# inc_node_data is optional: its default used to be a Set{Any}, which the keyword's type Set{String} rejects.
@testset "graph files without inc_node_data" begin
    plain = joinpath(testdir, "test_graphs", "4x4pct_2x2cnty.json")
    @test BaseGraph(plain, "pop").num_nodes == 16
    @test MultiLevelGraph(plain, "pop", "pct") isa MultiLevelGraph
    @test MultiLevelGraph(plain, "pop", ["pct"]) isa MultiLevelGraph
end
