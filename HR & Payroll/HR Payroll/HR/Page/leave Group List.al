page 33066369 "Leave Group"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Leave Group";
    CardPageId = "Leave Group Card";
    layout
    {
        area(Content)
        {
            repeater(Repeate)
            {
                field(Code; Rec.Code)
                {

                }
                field(Description; Rec.Description) { }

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