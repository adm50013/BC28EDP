page 33066367 "Weekly Off Applicabil Subpage"
{
    PageType = ListPart;
    SourceTable = "Weekly Off Applicability";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Applies To"; Rec."Applies To") { }
                field("Reference Code"; Rec."Reference Code") { }
            }
        }
    }
}