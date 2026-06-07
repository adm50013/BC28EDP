page 33066398 "Leave Allocation"
{
    PageType = Card;
    Caption = 'Leave Allocation';
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Year Start Date"; YearStartDate) { }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Generate)
            {
                Caption = 'Generate Allocation';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    AllocMgt: Codeunit "Leave Allocation Mgt";
                begin
                    AllocMgt.GenerateLeaveAllocation(YearStartDate);
                end;
            }
        }
    }

    var
        YearStartDate: Date;
}