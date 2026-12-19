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
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"customer_id", Int64.Type}, {"name", type text}, {"EMAIL", type text}, {"gender", type text}, {"dob", type text}, {"location", type text}}),
  #"Capitalized each word" = Table.TransformColumns(#"Changed column type", {{"name", each Text.Proper(_), type nullable text}}),
  #"Lowercased text" = Table.TransformColumns(#"Capitalized each word", {{"EMAIL", each Text.Lower(_), type nullable text}}),
  #"Replaced value" = Table.ReplaceValue(#"Lowercased text", "F", "Female", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 1" = Table.ReplaceValue(#"Replaced value", "male", "Male", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 2" = Table.ReplaceValue(#"Replaced value 1", "FeMale", "Female", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 3" = Table.ReplaceValue(#"Replaced value 2", "f", "Female", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 4" = Table.ReplaceValue(#"Replaced value 3", "MALE", "Male", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 5" = Table.ReplaceValue(#"Replaced value 4", "M", "Male", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 6" = Table.ReplaceValue(#"Replaced value 5", "Maleale", "Male", Replacer.ReplaceText, {"gender"}),
  #"Replaced value 7" = Table.ReplaceValue(#"Replaced value 6", "FemaleeMale", "Female", Replacer.ReplaceText, {"gender"}),
  #"Parsed date" = Table.TransformColumns(#"Replaced value 7", {{"dob", each Date.From(DateTimeZone.From(_)), type nullable date}}),
  #"Capitalized each word 1" = Table.TransformColumns(#"Parsed date", {{"location", each Text.Proper(_), type nullable text}}),
  #"Merged queries" = Table.NestedJoin(#"Capitalized each word 1", {"customer_id"}, #"orders csv", {"customer_id"}, "orders csv", JoinKind.LeftOuter),
  Navigation = #"Merged queries"{9}[dob]
in
  Navigation;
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
  #"Parsed date" = Table.TransformColumns(#"Changed column type", {{"order_date", each Date.From(DateTimeZone.From(_)), type nullable date}}),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Parsed date", {{"amount", Currency.Type}}),
  #"Capitalized each word" = Table.TransformColumns(#"Changed column type 1", {{"status", each Text.Proper(_), type nullable text}})
in
  #"Capitalized each word";
shared #"customers csv_DataDestination" = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "decd36e2-1395-4464-b13c-989f7d268b6e"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "44adf705-67ba-4a11-917d-31f1ecfc6b89"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dbo", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "customers csv", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
