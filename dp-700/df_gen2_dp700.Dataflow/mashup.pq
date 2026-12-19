[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "customers csv_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared #"customers csv" = let
  Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
  #"Navigation 1" = Source{[workspaceId = "decd36e2-1395-4464-b13c-989f7d268b6e"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "44adf705-67ba-4a11-917d-31f1ecfc6b89"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Id = "Files", ItemKind = "Folder"]}[Data],
  #"Navigation 4" = #"Navigation 3"{[Name = "data_sink"]}[Content],
  #"Navigation 5" = #"Navigation 4"{[Name = "customers.csv"]}[Content],
  #"Imported CSV" = Csv.Document(#"Navigation 5", [Delimiter = ",", Columns = 6, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(#"Imported CSV", [PromoteAllScalars = true]),
  #"Replaced value" = Table.ReplaceValue(#"Promoted headers", "MALE", "Male", Replacer.ReplaceText, {"gender"}),
  #"Changed column type" = Table.TransformColumnTypes(#"Replaced value", {{"customer_id", Int64.Type}}),
  #"Replaced value 1" = Table.ReplaceValue(#"Changed column type", "male", "Male", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 2" = Table.ReplaceValue(#"Replaced value 1", "M", "Male", Replacer.ReplaceValue, {"gender"}),
  #"Replaced value 3" = Table.ReplaceValue(#"Replaced value 2", "f, F, feMale", "Female", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 4" = Table.ReplaceValue(#"Replaced value 3", "f", "Female", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 5" = Table.ReplaceValue(#"Replaced value 4", "F", "Female", Replacer.ReplaceValue, {"gender"}),
  #"Replaced value 6" = Table.ReplaceValue(#"Replaced value 5", "FemaleeMale", "Female", Replacer.ReplaceValue, {"gender"}),
  #"Capitalized each word" = Table.TransformColumns(#"Replaced value 6", {{"location", each Text.Proper(_), type nullable text}}),
  #"Capitalized each word 1" = Table.TransformColumns(#"Capitalized each word", {{"name", each Text.Proper(_), type nullable text}}),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Capitalized each word 1", {{"dob", type date}}),
  #"Replaced value 7" = Table.ReplaceValue(#"Changed column type 1", "", null, Replacer.ReplaceValue, {"name"}),
  #"Replaced value 8" = Table.ReplaceValue(#"Replaced value 7", "", null, Replacer.ReplaceValue, {"gender"}),
  #"Removed errors" = Table.RemoveRowsWithErrors(#"Replaced value 8", {"dob"})
in
  #"Removed errors";
shared #"orders csv" = let
  Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
  #"Navigation 1" = Source{[workspaceId = "decd36e2-1395-4464-b13c-989f7d268b6e"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "44adf705-67ba-4a11-917d-31f1ecfc6b89"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Id = "Files", ItemKind = "Folder"]}[Data],
  #"Navigation 4" = #"Navigation 3"{[Name = "data_sink"]}[Content],
  #"Navigation 5" = #"Navigation 4"{[Name = "orders.csv"]}[Content],
  #"Imported CSV" = Csv.Document(#"Navigation 5", [Delimiter = ",", Columns = 5, QuoteStyle = QuoteStyle.None]),
  #"Promoted headers" = Table.PromoteHeaders(#"Imported CSV", [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"order_id", Int64.Type}, {"customer_id", Int64.Type}, {"order_date", type text}, {"amount", type number}, {"status", type text}}),
  #"Replaced value" = Table.ReplaceValue(#"Changed column type", null, 0, Replacer.ReplaceValue, {"amount"}),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Replaced value", {{"customer_id", Int64.Type}, {"order_date", type date}})
in
  #"Changed column type 1";
shared #"customers csv_DataDestination" = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "49227568-440b-459d-8812-c6538869cdef"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "e52cedd0-48a9-4931-8b3c-56a886600b0e"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dp700_e004", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "customers_csv", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
shared Merge = let
  Source = Table.NestedJoin(#"orders csv", {"customer_id"}, #"customers csv", {"customer_id"}, "customers csv", JoinKind.Inner),
  #"Expanded customers csv" = Table.ExpandTableColumn(Source, "customers csv", {"name", "EMAIL", "gender", "dob", "location"}, {"name", "EMAIL", "gender", "dob", "location"}),
  #"Replaced value" = Table.ReplaceValue(#"Expanded customers csv", "", null, Replacer.ReplaceValue, {"name"}),
  #"Replaced value 1" = Table.ReplaceValue(#"Replaced value", "", null, Replacer.ReplaceValue, {"gender"}),
  #"Replaced errors" = Table.ReplaceErrorValues(#"Replaced value 1", {{"dob", #date(2022, 1, 1)}})
in
  #"Replaced errors";
