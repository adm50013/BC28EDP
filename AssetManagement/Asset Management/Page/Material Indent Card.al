page 33066123 "Material Indent Card"
{
    PageType = Document;
    SourceTable = "Material Indent Header";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Editable = IsEditable;
                field("No."; Rec."No.") { }
                field("Date"; Rec."Date") { }
                field("Requester ID"; Rec."Requester ID") { }
                field("Requester Name"; Rec."Requester Name") { }
                field("Department Code"; Rec."Department Code") { }
                //   field("Location Code"; Rec."Location Code") { }
                field("Approval Status"; Rec."Status") { }
                field("Remarks"; Rec."Remarks") { }
            }

            part(Lines; "Material Indent Subpage")
            {
                SubPageLink = "Document No." = FIELD("No.");
                Editable = IsEditable;
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(CheckAvailability)
            {
                Caption = 'Check Availability';
                Image = Calculate;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                trigger OnAction()
                var
                    IndentCU: Codeunit "Material Indent CU";
                begin
                    IndentCU.CheckStock(Rec);
                end;
            }

            action(SendApproval)
            {
                Caption = 'Send for Approval';
                Image = SendApprovalRequest;
                Promoted = true;
                PromotedCategory = Process;
                Visible = ShowSendApproval;
                trigger OnAction()
                var
                    //ApprovalCU: Codeunit "Indent Workflow Events";
                    IndentWorkflowMgnt: Codeunit "Indent Workflow Mgnt";
                    RecRef: RecordRef;
                begin
                    RecRef.GetTable(Rec);
                    if IndentWorkflowMgnt.CheckApprovalsWorkflowEnabled(RecRef) then
                        IndentWorkflowMgnt.OnSendWorkflowForApproval(RecRef);
                end;
            }
            action(CancelApprovalRequest)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Cancel Approval Re&quest';
                Enabled = CanCancelApprovalForRecord;
                Image = CancelApprovalRequest;
                ToolTip = 'Cancel the approval request.';
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    IndentWorkflowMgnt: Codeunit "Indent Workflow Mgnt";
                    RecRef: RecordRef;
                begin
                    RecRef.GetTable(Rec);
                    IndentWorkflowMgnt.OnCancelWorkflowForApproval(RecRef);
                end;
            }
            action(Approvals)
            {
                ApplicationArea = All;
                Caption = 'Approvals';
                Image = Approvals;
                ToolTip = 'View approval requests.';
                Promoted = true;
                PromotedCategory = Process;
                // PromotedCategory = New;
                Visible = (Rec.Status <> Rec.Status::Open);
                trigger OnAction()
                begin
                    ApprovalsMgmt.OpenApprovalEntriesPage(Rec.RecordId);
                end;
            }

            action(ProcessIndent)
            {
                Caption = 'Process Indent';
                Image = Process;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    IndentCU: Codeunit "Material Indent CU";
                    IssueHeader: Record "Material Issue Header";
                    PurchHeader: Record "Purchase Indent Header";
                //  MaterialSetup: Record "Material Setup";
                begin
                    if ShowSendApproval then
                        Rec.TestField(rec.Status, Rec.Status::Approved);
                    // 🔹 Process (DB operations)
                    IndentCU.CreateMaterialIssue(Rec, IssueHeader, PurchHeader);

                    // 🔥 IMPORTANT: Release transaction lock
                    COMMIT;

                    // 🔹 Now safe to open pages

                    if (IssueHeader."No." <> '') and (PurchHeader."No." <> '') then begin

                        Message('Issue %1 and Purchase %2 created.',
                            IssueHeader."No.", PurchHeader."No.");

                        // Step 1: Open Issue (blocking)
                        Page.RunModal(Page::"Material Issue Card", IssueHeader);

                        // Step 2: Open Purchase
                        Page.Run(Page::"Purchase Indent Card", PurchHeader);
                    end

                    else if IssueHeader."No." <> '' then begin
                        if Confirm('Open Material Issue %1?', true, IssueHeader."No.") then
                            Page.Run(Page::"Material Issue Card", IssueHeader);
                    end

                    else if PurchHeader."No." <> '' then begin
                        if Confirm('Open Purchase Indent %1?', true, PurchHeader."No.") then
                            Page.Run(Page::"Purchase Indent Card", PurchHeader);
                    end;
                end;
            }
        }
        area(Creation)
        {
            group(Approval)
            {
                Caption = 'Approval';
                action(Approve)
                {
                    ApplicationArea = All;
                    Caption = 'Approve';
                    Image = Approve;
                    ToolTip = 'Approve the requested changes.';
                    Promoted = true;
                    PromotedCategory = New;
                    Visible = OpenApprovalEntriesExistCurrUser;
                    trigger OnAction()
                    begin
                        ApprovalsMgmt.ApproveRecordApprovalRequest(Rec.RecordId);
                    end;
                }
                action(Reject)
                {
                    ApplicationArea = All;
                    Caption = 'Reject';
                    Image = Reject;
                    ToolTip = 'Reject the approval request.';
                    Visible = OpenApprovalEntriesExistCurrUser;
                    Promoted = true;
                    PromotedCategory = New;
                    trigger OnAction()
                    begin
                        ApprovalsMgmt.RejectRecordApprovalRequest(Rec.RecordId);
                    end;
                }
                action(Delegate)
                {
                    ApplicationArea = All;
                    Caption = 'Delegate';
                    Image = Delegate;
                    ToolTip = 'Delegate the approval to a substitute approver.';
                    Visible = OpenApprovalEntriesExistCurrUser;
                    Promoted = true;
                    PromotedCategory = New;
                    trigger OnAction()

                    begin
                        ApprovalsMgmt.DelegateRecordApprovalRequest(Rec.RecordId);
                    end;
                }
                action(Comment)
                {
                    ApplicationArea = All;
                    Caption = 'Comments';
                    Image = ViewComments;
                    ToolTip = 'View or add comments for the record.';
                    Visible = OpenApprovalEntriesExistCurrUser;
                    Promoted = true;

                    PromotedCategory = New;


                    trigger OnAction()
                    begin
                        ApprovalsMgmt.GetApprovalComment(Rec);
                    end;
                }

            }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        OpenApprovalEntriesExistCurrUser := ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(Rec.RecordId);
        OpenApprovalEntriesExist := ApprovalsMgmt.HasOpenApprovalEntries(Rec.RecordId);
        CanCancelApprovalForRecord := ApprovalsMgmt.CanCancelApprovalForRecord(Rec.RecordId);
        HasApprovalEntries := ApprovalsMgmt.HasApprovalEntries(Rec.RecordId);
        IsEditable := (Rec.Status = Rec.Status::Open);
    end;

    trigger OnAfterGetRecord()
    var
        MaterialSetup: Record "Material Setup";
    begin
        if MaterialSetup.Get() then
            ShowSendApproval := MaterialSetup."M-Indent Approval Required"
        else
            ShowSendApproval := false;
    end;

    var
        OpenApprovalEntriesExistCurrUser, OpenApprovalEntriesExist, CanCancelApprovalForRecord
        , HasApprovalEntries : Boolean;
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        IsEditable: Boolean;

    var
        ShowSendApproval: Boolean;
}