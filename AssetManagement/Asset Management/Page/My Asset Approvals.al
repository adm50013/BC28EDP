page 33066130 "My Asset Approvals"
{
    PageType = List;
    SourceTable = "Asset Transfer Request";
    ApplicationArea = all;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("FA No."; Rec."FA No.") { }
                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field("Indent No"; Rec."Indent No") { }
                field("Issue No"; Rec."Issue No") { }
                field("From Employee"; Rec."From Employee") { }
                field("From Employee Name"; Rec."From Employee Name") { }
                field("Request Date"; Rec."Request Date") { }
                field("To Employee"; Rec."To Employee") { }
                field("To Employee Name"; Rec."To Employee Name") { }
                field("Approved Date"; Rec."Approved Date") { }
                field(Status; Rec.Status) { }
            }

        }

    }
    actions
    {
        area(Processing)
        {
            action("Approve")
            {
                Promoted = true;
                PromotedCategory = Process;
                Enabled = CanApprove;
                trigger OnAction()
                var
                    //AssetMgt: Codeunit "Material Issue CU";
                    AssetLifecycleMng: Codeunit "Asset Lifecycle Mgt";
                begin
                    // 🔥 Only receiver can approve
                    // if Rec."To Employee" <> UserId then
                    //     Error('You are not authorized.');

                    if Rec.Status = Rec.Status::Approved then
                        Error('It is Altrady approved');
                    Rec.Status := Rec.Status::Approved;
                    Rec."Approved Date" := CurrentDateTime;
                    Rec.Modify();

                    // 🔥 Execute Transfer
                    AssetLifecycleMng.TransferAssetFromRequest(Rec);

                    Message('Transfer approved and completed.');
                end;
            }

            action("Reject")
            {
                Promoted = true;
                PromotedCategory = Process;
                Enabled = CanReject;

                trigger OnAction()
                begin
                    // if Rec."To Employee" <> UserId then
                    //     Error('You are not authorized.');
                    if rec.Status = Rec.Status::Rejected then
                        Error('The Record is already rejected');
                    Rec.Status := Rec.Status::Rejected;
                    Rec.Modify();

                    Message('Transfer rejected.');
                end;
            }



        }
    }

    // trigger OnOpenPage()
    // begin
    //     Rec.SetRange("To Employee", UserId);
    //     Rec.SetRange(Status, Rec.Status::Pending);
    // end;
    trigger OnAfterGetRecord()
    begin
        // 🔥 Only allow when Pending Approval
        CanApprove := Rec.Status = Rec.Status::"Pending For Approval";
        CanReject := Rec.Status = Rec.Status::"Pending For Approval";

        // 🔥 Optional: Restrict by user
        // if Rec."To Employee" <> UserId then begin
        //     CanApprove := false;
        //     CanReject := false;
        // end;
    end;

    var
        CanApprove: Boolean;
        CanReject: Boolean;
}