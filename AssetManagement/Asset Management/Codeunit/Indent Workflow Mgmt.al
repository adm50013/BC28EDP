codeunit 33066113 "Indent Workflow Mgnt"
{
    procedure CheckApprovalsWorkflowEnabled(var RecRef: RecordRef): Boolean
    begin
        if not WorkflowMgt.CanExecuteWorkflow(RecRef, GetWorkflowCode(RUNWORKFLOWONSENDFORAPPROVALCODE, RecRef)) then
            Error(NoWorkflowEnabledErr);
        exit(true);
    end;

    procedure GetWorkflowCode(WorkflowCode: code[128]; RecRef: RecordRef): Code[128]
    begin
        exit(DelChr(StrSubstNo(WorkflowCode, RecRef.Name), '=', ' '));
    end;

    procedure GetWorkflowEventDesc(WorkflowEventDesc: Text; RecRef: RecordRef): Text
    begin
        exit(StrSubstNo(WorkflowEventDesc, RecRef.Name));
    end;

    [IntegrationEvent(false, false)]
    procedure OnSendWorkflowForApproval(var RecRef: RecordRef)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCancelWorkflowForApproval(var RecRef: RecordRef)
    begin
    end;


    // Add events to the library

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", OnAddWorkflowEventsToLibrary, '', false, false)]
    local procedure OnAddWorkflowEventsToLibrary()
    var
        RecRef: RecordRef;
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
    begin
        RecRef.Open(Database::"Material Indent Header");
        WorkflowEventHandling.AddEventToLibrary(GetWorkflowCode(RUNWORKFLOWONSENDFORAPPROVALCODE, RecRef), Database::"Material Indent Header",
        GetWorkflowEventDesc(WorkflowSendForApprovalEventDescTxt, RecRef), 0, false);
        WorkflowEventHandling.AddEventToLibrary(GetWorkflowCode(RUNWORKFLOWONCANCELFORAPPROVALCODE, RecRef), Database::"Material Indent Header",
        GetWorkflowEventDesc(WorkflowCancelForApprovalEventDescTxt, RecRef), 0, false);

    end;
    // handle the document;
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Indent Workflow Mgnt", 'OnSendWorkflowForApproval', '', false, false)]
    local procedure RunWorkflowOnSendWorkflowForApproval(var RecRef: RecordRef)
    begin
        WorkflowMgt.HandleEvent(GetWorkflowCode(RUNWORKFLOWONSENDFORAPPROVALCODE, RecRef), RecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Indent Workflow Mgnt", 'OnCancelWorkflowForApproval', '', false, false)]
    local procedure RunWorkflowOnCancelWorkflowForApproval(var RecRef: RecordRef)
    begin
        WorkflowMgt.HandleEvent(GetWorkflowCode(RUNWORKFLOWONCANCELFORAPPROVALCODE, RecRef), RecRef);
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", OnOpenDocument, '', false, false)]
    local procedure OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        MaterialIndentHeader: Record "Material Indent Header";
    begin
        case RecRef.Number of
            Database::"Material Indent Header":
                begin
                    RecRef.SetTable(MaterialIndentHeader);
                    MaterialIndentHeader.Validate(Status, MaterialIndentHeader.Status::Open);
                    MaterialIndentHeader.Modify(true);
                    Handled := true;
                end;

        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnSetStatusToPendingApproval, '', false, false)]
    local procedure OnSetStatusToPendingApproval(RecRef: RecordRef; var Variant: Variant; var IsHandled: Boolean)
    var
        MaterialIndentHeader: Record "Material Indent Header";
    begin
        case RecRef.Number of
            Database::"Material Indent Header":
                begin
                    RecRef.SetTable(MaterialIndentHeader);
                    MaterialIndentHeader.Validate(Status, MaterialIndentHeader.Status::"Pending Approval");
                    MaterialIndentHeader.Modify(true);
                    Variant := MaterialIndentHeader;
                    IsHandled := true;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    local procedure OnApproveApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        ApprovalEntryNext: Record "Approval Entry";
    begin
        // Find next approval entry
        ApprovalEntryNext.Reset();
        ApprovalEntryNext.SetRange("Record ID to Approve", ApprovalEntry."Record ID to Approve");
        ApprovalEntryNext.SetRange(Status, ApprovalEntryNext.Status::Created);

        if ApprovalEntryNext.FindFirst() then begin
            ApprovalEntryNext.Status := ApprovalEntryNext.Status::Open;
            ApprovalEntryNext.Modify();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnPopulateApprovalEntryArgument, '', false, false)]
    local procedure OnPopulateApprovalEntryArgument(var RecRef: RecordRef; var ApprovalEntryArgument: Record "Approval Entry"; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        MaterialIndentHeader: Record "Material Indent Header";
    begin
        case RecRef.Number of
            Database::"Material Indent Header":
                begin
                    RecRef.SetTable(MaterialIndentHeader);
                    ApprovalEntryArgument."Document No." := MaterialIndentHeader."No.";
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', false, false)]
    local procedure OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        MaterialIndentHeader: Record "Material Indent Header";
    begin
        case RecRef.Number of
            DataBase::"Material Indent Header":
                begin
                    RecRef.SetTable(MaterialIndentHeader);
                    MaterialIndentHeader.Validate(Status, MaterialIndentHeader.Status::Approved);
                    MaterialIndentHeader.Modify(true);
                    Handled := true;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    local procedure OnRejectApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        MaterialIndentHeader: Record "Material Indent Header";
        v: Codeunit "Record Restriction Mgt.";
    begin
        case ApprovalEntry."Table ID" of
            DataBase::"Material Indent Header":
                begin
                    if MaterialIndentHeader.Get(ApprovalEntry."Document No.") then begin
                        MaterialIndentHeader.Validate(Status, MaterialIndentHeader.Status::Rejected);
                        MaterialIndentHeader.Modify(true);
                    end;
                end;
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Indent Workflow Mgnt", 'OnCancelWorkflowForApproval', '', false, false)]
    local procedure SetStatusCancelled(var RecRef: RecordRef)
    var
        MaterialIndentHeader: Record "Material Indent Header";
    begin
        case RecRef.Number of
            Database::"Material Indent Header":
                begin
                    RecRef.SetTable(MaterialIndentHeader);
                    MaterialIndentHeader.Validate(Status, MaterialIndentHeader.Status::Cancelled);
                    MaterialIndentHeader.Modify(true);
                end;
        end;
    end;

    var
        myInt: Integer;
        WorkflowMgt: Codeunit "Workflow Management";
        RUNWORKFLOWONSENDFORAPPROVALCODE: Label 'RUNWORKFLOWONSEND%1FORAPPROVAL';
        RUNWORKFLOWONCANCELFORAPPROVALCODE: Label 'RUNWORKFLOWONCANCEL%1FORAPPROVAL';
        NoWorkflowEnabledErr: Label 'No approval workflow for this record type is enabled.';
        WorkflowSendForApprovalEventDescTxt: Label 'Approval of %1 is requested.';
        WorkflowCancelForApprovalEventDescTxt: Label 'Approval of %1 is canceled.';

}