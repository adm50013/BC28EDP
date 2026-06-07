page 33066134 "Space Type List"
{
    PageType = List;
    SourceTable = "Space Type Master";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Code; Rec.Code) { }
                field(Description; Rec.Description) { }
                field(Prefix; Rec.Prefix) { }
                field("Is Room"; Rec."Is Room") { }
                field("Is Lab"; Rec."Is Lab") { }
                field("Is Open Area"; Rec."Is Open Area") { }
            }
        }
    }
}