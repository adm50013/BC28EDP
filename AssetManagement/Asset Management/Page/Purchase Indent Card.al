page 33066131 "Purchase Indent Card"
{
    PageType = Document;
    SourceTable = "Purchase Indent Header";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Date"; Rec."Date") { }
                field("Indent No."; Rec."Indent No.") { }
                field("Vendor No."; Rec."Vendor No.") { }
                field("Vendor Name"; Rec."Vendor Name") { Editable = false; }
                field(Remarks; Rec.Remarks) { }
                field("Status"; Rec."Status") { Editable = false; }
                // field("Approval Status"; Rec."Approval Status") { }
            }

            part(Lines; "Purchase Indent Subpage")
            {
                SubPageLink = "Document No." = FIELD("No.");
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(SendForApproval)
            {
                Caption = 'Send for Approval';
                Image = SendApprovalRequest;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                trigger OnAction()
                begin
                    if Rec.Status <> Rec.Status::Open then
                        Error('Only open document can be sent.');

                    Rec.Status := Rec.Status::"Pending Approval";
                    Rec.Modify();

                    Message('Sent for approval.');
                end;
            }

            action(Approve)
            {
                Caption = 'Approve';
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                trigger OnAction()
                begin
                    if Rec.Status <> Rec.Status::"Pending Approval" then
                        Error('Document must be pending.');

                    Rec.Status := Rec.Status::Approved;
                    Rec.Modify();

                    Message('Approved.');
                end;
            }

            action(ConvertToPO)
            {
                Caption = 'Convert to Purchase Order';
                Image = CreateOrder;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    CU: Codeunit "Material Indent CU";
                begin

                    CU.ConvertToPurchaseOrder(Rec);
                end;
            }
        }
    }
}