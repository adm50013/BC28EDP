page 33066124 "Material Indent List"
{
    PageType = List;
    SourceTable = "Material Indent Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Material Indent Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field("Date"; Rec."Date") { }
                field("Requester ID"; Rec."Requester ID") { }
                field("Department Code"; Rec."Department Code") { }
                field("Status"; Rec."Status") { }
            }
        }
    }
}