page 33066406 "Portal User Group List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Portal User Group";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("User Group Code"; Rec."User Group Code")
                {

                }
                field(Description; Rec.Description) { }
                field("Block Group"; Rec."Block Group") { }
            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {

                trigger OnAction()
                begin

                end;
            }
        }
    }
}