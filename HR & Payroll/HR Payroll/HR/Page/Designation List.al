page 33066396 "Designation List"
{
    PageType = List;
    SourceTable = "Designation";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code") { }
                field("Description"; Rec."Description") { }
            }
        }
    }
}