page 33066114 "Asset Headline"
{
    PageType = HeadlinePart;
    ApplicationArea = All;
    Caption = 'Asset Headline';

    layout
    {
        area(content)
        {
            group(Group)
            {
                field(HeadlineText; HeadlineText)
                {
                    ApplicationArea = All;
                    Style = Strong;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        GenerateHeadline();
    end;

    var
        HeadlineText: Text[250];

    local procedure GenerateHeadline()
    var
        Assign: Record "Asset Assignment";
        Deploy: Record "Asset Deployment";
        PendingTransfer: Record "Asset Transfer Request";
    begin
        HeadlineText :=
            'Asset Management';

        // 🔹 Add dynamic info
        HeadlineText += ' | Total Assets: ' + Format(Assign.Count);

        PendingTransfer.SetRange(Status, PendingTransfer.Status::"Pending For Approval");
        HeadlineText += ' | Pending Transfers: ' + Format(PendingTransfer.Count);
    end;
}