/****** Object:  Table [dbo].[WorkflowApprovalHistory]    Script Date: 19/3/2026 12:27:21 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowApprovalHistory]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowApprovalHistory](
		[Id] [uniqueidentifier] NOT NULL,
		[ProcessId] [uniqueidentifier] NOT NULL,
		[IdentityId] [nvarchar](256) NULL,
		[AllowedTo] [nvarchar](max) NULL,
		[TransitionTime] [datetime] NULL,
		[Sort] [bigint] NULL,
		[InitialState] [nvarchar](1024) NOT NULL,
		[DestinationState] [nvarchar](1024) NOT NULL,
		[TriggerName] [nvarchar](1024) NULL,
		[Commentary] [nvarchar](max) NULL,
	 CONSTRAINT [PK_WorkflowApprovalHistory] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

/****** Object:  Table [dbo].[WorkflowForm]    Script Date: 19/3/2026 12:27:28 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowForm]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowForm](
		[Id] [uniqueidentifier] NOT NULL,
		[Name] [nvarchar](512) NOT NULL,
		[Version] [int] NOT NULL,
		[CreationDate] [datetime] NOT NULL,
		[UpdatedDate] [datetime] NOT NULL,
		[Definition] [nvarchar](max) NOT NULL,
		[Lock] [int] NOT NULL,
	 CONSTRAINT [PK_WorkflowForm] PRIMARY KEY CLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	 CONSTRAINT [UQ_WorkflowForm_Name_Version] UNIQUE NONCLUSTERED 
	(
		[Name] ASC,
		[Version] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	ALTER TABLE [dbo].[WorkflowForm] ADD  DEFAULT (getdate()) FOR [CreationDate]

	ALTER TABLE [dbo].[WorkflowForm] ADD  DEFAULT (getdate()) FOR [UpdatedDate]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowGlobalParameter]    Script Date: 19/3/2026 12:27:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowGlobalParameter]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowGlobalParameter](
		[Id] [uniqueidentifier] NOT NULL,
		[Type] [nvarchar](306) NOT NULL,
		[Name] [nvarchar](128) NOT NULL,
		[Value] [nvarchar](max) NOT NULL,
	 CONSTRAINT [PK_WorkflowGlobalParameter] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO



GO

/****** Object:  Table [dbo].[WorkflowInbox]    Script Date: 19/3/2026 12:27:55 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowInbox]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowInbox](
		[Id] [uniqueidentifier] NOT NULL,
		[ProcessId] [uniqueidentifier] NOT NULL,
		[IdentityId] [nvarchar](256) NOT NULL,
		[AddingDate] [datetime] NOT NULL,
		[AvailableCommands] [nvarchar](max) NOT NULL,
	 CONSTRAINT [PK_WorkflowInbox] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	ALTER TABLE [dbo].[WorkflowInbox] ADD  DEFAULT (getdate()) FOR [AddingDate]

	ALTER TABLE [dbo].[WorkflowInbox] ADD  DEFAULT ('') FOR [AvailableCommands]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowLanguageScheme]    Script Date: 19/3/2026 12:28:05 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowLanguageScheme]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowLanguageScheme](
		[Id] [uniqueidentifier] NOT NULL,
		[SchemeCode] [nvarchar](256) NOT NULL,
		[Scheme] [nvarchar](max) NULL,
		[Language] [nvarchar](256) NOT NULL,
	 CONSTRAINT [PK_WorkflowLanguageScheme] PRIMARY KEY CLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowProcessAssignment]    Script Date: 19/3/2026 12:28:21 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessAssignment]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessAssignment](
		[Id] [uniqueidentifier] NOT NULL,
		[AssignmentCode] [nvarchar](2048) NOT NULL,
		[ProcessId] [uniqueidentifier] NOT NULL,
		[Name] [nvarchar](max) NOT NULL,
		[Description] [nvarchar](max) NULL,
		[StatusState] [nvarchar](max) NOT NULL,
		[DateCreation] [datetime] NOT NULL,
		[DateStart] [datetime] NULL,
		[DateFinish] [datetime] NULL,
		[DeadlineToStart] [datetime] NULL,
		[DeadlineToComplete] [datetime] NULL,
		[Executor] [nvarchar](256) NOT NULL,
		[Observers] [nvarchar](max) NULL,
		[Tags] [nvarchar](max) NULL,
		[IsActive] [bit] NOT NULL,
		[IsDeleted] [bit] NOT NULL,
	 CONSTRAINT [PK_WorkflowProcessAssignment] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowProcessInstance]    Script Date: 19/3/2026 12:28:28 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessInstance]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessInstance](
		[Id] [uniqueidentifier] NOT NULL,
		[StateName] [nvarchar](max) NULL,
		[ActivityName] [nvarchar](max) NOT NULL,
		[SchemeId] [uniqueidentifier] NULL,
		[PreviousState] [nvarchar](max) NULL,
		[PreviousStateForDirect] [nvarchar](max) NULL,
		[PreviousStateForReverse] [nvarchar](max) NULL,
		[PreviousActivity] [nvarchar](max) NULL,
		[PreviousActivityForDirect] [nvarchar](max) NULL,
		[PreviousActivityForReverse] [nvarchar](max) NULL,
		[ParentProcessId] [uniqueidentifier] NULL,
		[RootProcessId] [uniqueidentifier] NOT NULL,
		[IsDeterminingParametersChanged] [bit] NOT NULL,
		[TenantId] [nvarchar](1024) NULL,
		[StartingTransition] [nvarchar](max) NULL,
		[SubprocessName] [nvarchar](max) NULL,
		[CreationDate] [datetime] NOT NULL,
		[LastTransitionDate] [datetime] NULL,
		[CalendarName] [nvarchar](450) NULL,
	 CONSTRAINT [PK_WorkflowProcessInstance] PRIMARY KEY CLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	ALTER TABLE [dbo].[WorkflowProcessInstance] ADD  DEFAULT ((0)) FOR [IsDeterminingParametersChanged]

	ALTER TABLE [dbo].[WorkflowProcessInstance] ADD  CONSTRAINT [DF_WorkflowProcessInstance_CreationDate]  DEFAULT (getdate()) FOR [CreationDate]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowProcessInstancePersistence]    Script Date: 19/3/2026 12:28:41 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessInstancePersistence]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessInstancePersistence](
		[Id] [uniqueidentifier] NOT NULL,
		[ProcessId] [uniqueidentifier] NOT NULL,
		[ParameterName] [nvarchar](900) NOT NULL,
		[Value] [nvarchar](max) NOT NULL,
	 CONSTRAINT [PK_WorkflowProcessInstancePersistence] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowProcessInstanceStatus]    Script Date: 19/3/2026 12:28:48 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessInstanceStatus]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessInstanceStatus](
		[Id] [uniqueidentifier] NOT NULL,
		[Status] [tinyint] NOT NULL,
		[Lock] [uniqueidentifier] NOT NULL,
		[RuntimeId] [nvarchar](450) NOT NULL,
		[SetTime] [datetime] NOT NULL,
	 CONSTRAINT [PK_WorkflowProcessInstanceStatus] PRIMARY KEY CLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowProcessScheme]    Script Date: 19/3/2026 12:28:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessScheme]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessScheme](
		[Id] [uniqueidentifier] NOT NULL,
		[Scheme] [ntext] NOT NULL,
		[DefiningParameters] [ntext] NOT NULL,
		[DefiningParametersHash] [nvarchar](24) NOT NULL,
		[SchemeCode] [nvarchar](256) NOT NULL,
		[IsObsolete] [bit] NOT NULL,
		[RootSchemeCode] [nvarchar](256) NULL,
		[RootSchemeId] [uniqueidentifier] NULL,
		[AllowedActivities] [nvarchar](max) NULL,
		[StartingTransition] [nvarchar](max) NULL,
	 CONSTRAINT [PK_WorkflowProcessScheme] PRIMARY KEY CLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	ALTER TABLE [dbo].[WorkflowProcessScheme] ADD  DEFAULT ((0)) FOR [IsObsolete]
END
GO

GO

/****** Object:  Table [dbo].[WorkflowProcessTimer]    Script Date: 19/3/2026 12:29:04 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessTimer]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessTimer](
		[Id] [uniqueidentifier] NOT NULL,
		[ProcessId] [uniqueidentifier] NOT NULL,
		[RootProcessId] [uniqueidentifier] NOT NULL,
		[Name] [nvarchar](900) NOT NULL,
		[NextExecutionDateTime] [datetime] NOT NULL,
		[Ignore] [bit] NOT NULL,
	 CONSTRAINT [PK_WorkflowProcessTimer] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowProcessTransitionHistory]    Script Date: 19/3/2026 12:29:15 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowProcessTransitionHistory]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowProcessTransitionHistory](
		[Id] [uniqueidentifier] NOT NULL,
		[ProcessId] [uniqueidentifier] NOT NULL,
		[ExecutorIdentityId] [nvarchar](256) NULL,
		[ActorIdentityId] [nvarchar](256) NULL,
		[ExecutorName] [nvarchar](256) NULL,
		[ActorName] [nvarchar](256) NULL,
		[FromActivityName] [nvarchar](max) NOT NULL,
		[ToActivityName] [nvarchar](max) NOT NULL,
		[ToStateName] [nvarchar](max) NULL,
		[TransitionTime] [datetime] NOT NULL,
		[TransitionClassifier] [nvarchar](max) NOT NULL,
		[IsFinalised] [bit] NOT NULL,
		[FromStateName] [nvarchar](max) NULL,
		[TriggerName] [nvarchar](max) NULL,
		[StartTransitionTime] [datetime] NULL,
		[TransitionDuration] [bigint] NULL,
	 CONSTRAINT [PK_WorkflowProcessTransitionHistory] PRIMARY KEY NONCLUSTERED 
	(
		[Id] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowRuntime]    Script Date: 19/3/2026 12:29:30 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowRuntime]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowRuntime](
		[RuntimeId] [nvarchar](450) NOT NULL,
		[Lock] [uniqueidentifier] NOT NULL,
		[Status] [tinyint] NOT NULL,
		[RestorerId] [nvarchar](450) NULL,
		[NextTimerTime] [datetime] NULL,
		[NextServiceTimerTime] [datetime] NULL,
		[LastAliveSignal] [datetime] NULL,
	 CONSTRAINT [PK_WorkflowRuntime] PRIMARY KEY CLUSTERED 
	(
		[RuntimeId] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY]
END
GO


GO

/****** Object:  Table [dbo].[WorkflowScheme]    Script Date: 19/3/2026 12:29:38 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowScheme]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowScheme](
		[Code] [nvarchar](256) NOT NULL,
		[Scheme] [nvarchar](max) NOT NULL,
		[CanBeInlined] [bit] NOT NULL,
		[InlinedSchemes] [nvarchar](max) NULL,
		[Tags] [nvarchar](max) NULL,
	 CONSTRAINT [PK_WorkflowScheme] PRIMARY KEY CLUSTERED 
	(
		[Code] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	ALTER TABLE [dbo].[WorkflowScheme] ADD  DEFAULT ((0)) FOR [CanBeInlined]
END
GO

/****** Object:  Table [dbo].[WorkflowSync]    Script Date: 19/3/2026 12:29:45 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[WorkflowSync]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[WorkflowSync](
		[Name] [nvarchar](450) NOT NULL,
		[Lock] [uniqueidentifier] NOT NULL,
	 CONSTRAINT [PK_WorkflowSync] PRIMARY KEY CLUSTERED 
	(
		[Name] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	) ON [PRIMARY]
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
IF OBJECT_ID(N'[dbo].[Employee]', N'U') IS NULL
BEGIN

CREATE TABLE [dbo].[Employee](
	[Id] [uniqueidentifier] NOT NULL,
	[Name] [nvarchar](256) NOT NULL,
 CONSTRAINT [PK_Employee] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

END

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[Roles]', N'U') IS NULL
	BEGIN

		CREATE TABLE [dbo].[Roles](
			[Id] [uniqueidentifier] NOT NULL,
			[Name] [nvarchar](256) NOT NULL,
		CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED 
		(
			[Id] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
		) ON [PRIMARY]
		
	END


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
IF OBJECT_ID(N'[dbo].[EmployeeRole]', N'U') IS NULL
BEGIN

/****** Object:  Table [dbo].[EmployeeRole]    Script Date: 21/3/2026 8:41:38 AM ******/

CREATE TABLE [dbo].[EmployeeRole](
	[EmployeeId] [uniqueidentifier] NOT NULL,
	[RoleId] [uniqueidentifier] NOT NULL,
 CONSTRAINT [PK_EmployeeRoles] PRIMARY KEY CLUSTERED 
(
	[EmployeeId] ASC,
	[RoleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[EmployeeRole]  WITH CHECK ADD  CONSTRAINT [FK_EmployeeRole_Employee] FOREIGN KEY([EmployeeId])
REFERENCES [dbo].[Employee] ([Id])
ON UPDATE CASCADE
ON DELETE CASCADE

ALTER TABLE [dbo].[EmployeeRole] CHECK CONSTRAINT [FK_EmployeeRole_Employee]


ALTER TABLE [dbo].[EmployeeRole]  WITH CHECK ADD  CONSTRAINT [FK_EmployeeRole_Roles] FOREIGN KEY([RoleId])
REFERENCES [dbo].[Roles] ([Id])
ON UPDATE CASCADE
ON DELETE CASCADE


ALTER TABLE [dbo].[EmployeeRole] CHECK CONSTRAINT [FK_EmployeeRole_Roles]

END


/****** Object:  Table [dbo].[Document]    Script Date: 19/3/2026 2:33:18 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[Document]', N'U') IS NULL
BEGIN

CREATE TABLE [dbo].[Document](
	[Id] [uniqueidentifier] NOT NULL,
	[Number] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](256) NOT NULL,
	[ContributorId] [uniqueidentifier] NOT NULL,
	[ApprovalId] [uniqueidentifier] NULL,
	[State] [nvarchar](1024) NOT NULL,
	[StateName] [nvarchar](1024) NULL,
 CONSTRAINT [PK_Document] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[Document] ADD  DEFAULT ('VacationRequestCreated') FOR [State]

ALTER TABLE [dbo].[Document]  WITH CHECK ADD  CONSTRAINT [FK_Document_Employee] FOREIGN KEY([ApprovalId])
REFERENCES [dbo].[Employee] ([Id])

ALTER TABLE [dbo].[Document] CHECK CONSTRAINT [FK_Document_Employee]

ALTER TABLE [dbo].[Document]  WITH CHECK ADD  CONSTRAINT [FK_Document_Employee1] FOREIGN KEY([ContributorId])
REFERENCES [dbo].[Employee] ([Id])
ON UPDATE CASCADE
ON DELETE CASCADE

ALTER TABLE [dbo].[Document] CHECK CONSTRAINT [FK_Document_Employee1]

END
GO

/****** Object:  Table [dbo].[Users]    Script Date: 19/3/2026 12:56:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[Users]', N'U') IS NULL
BEGIN
	CREATE TABLE [dbo].[Users](
		[Id] [uniqueidentifier] NOT NULL,
		[Name] [nvarchar](250) NOT NULL,
		[Password] [nvarchar](250) NOT NULL,
		[Permissions] [nvarchar](max) NULL
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[Users] WHERE [Name] = N'admin')
BEGIN
	INSERT INTO [dbo].[Users] ([Id], [Name], [Password], [Permissions])
	VALUES (
		'DC42ABBE-E1A4-4BC2-AE78-FE140CAF9EFA',
		N'admin',
		N'admin',
		N'[
"workflow-api.data.schemes.get",
"workflow-api.data.global-parameters.create-collection",
"workflow-api.data.processes.transitions.delete-collection",
"workflow-api.designer",
"workflow-api.rpc.get-current-state-name",
"workflow-api.rpc.bulk-create-instance",
"workflow-api.data.global-parameters.create",
"workflow-api.data.processes.approvals.delete",
"workflow-api.rpc.pre-execute-from-initial-activity",
"workflow-api.rpc.bulk-get-process-instances-tree",
"workflow-api.rpc.set-activity-without-execution",
"workflow-api.rpc.set-state-with-execution",
"workflow-api.data.processes.parameters.delete",
"workflow-api.data.schemes.get-collection",
"workflow-api.rpc.update-scheme-if-obsolete",
"workflow-api.rpc.bulk-get-process-instance",
"workflow-api.data.global-parameters.get-collection",
"workflow-api.rpc.log-debug",
"workflow-api.data.runtimes.get",
"workflow-api.data.processes.transitions.get",
"workflow-api.rpc.runtime-cold-start",
"workflow-api.rpc.get-current-state",
"workflow-api.search.processes.timers",
"workflow-api.data.statuses.get-collection",
"workflow-api.data.processes.parameters.get-collection",
"workflow-api.data.processes.transitions.get-collection",
"workflow-api.data.processes.approvals.delete-collection",
"workflow-api.data.processes.timers.update",
"workflow-api.rpc.get-process-instance-tree",
"workflow-api.data.processes.update",
"workflow-api.rpc.get-process-scheme",
"workflow-api.data.processes.parameters.update",
"workflow-api.data.processes.parameters.get",
"workflow-api.data.processes.inbox-entries.delete-collection",
"workflow-api.rpc.pre-execute-from-current-activity",
"workflow-api.data.processes.timers.delete-collection",
"workflow-api.search.processes",
"workflow-api.rpc.bulk-update-scheme-if-obsolete",
"workflow-api.rpc.get-process-parameter",
"workflow-api.data.schemes.delete-collection",
"workflow-api.rpc.delete-instance",
"workflow-api.rpc.set-activity-with-execution",
"workflow-api.rpc.get-available-states-to-set",
"workflow-api.readiness",
"workflow-api.search.processes.parameters",
"workflow-api.search.global-parameters",
"workflow-api.rpc.runtime-get-running-status",
"workflow-api.data.statuses.get",
"workflow-api.data.processes.timers.get-collection",
"workflow-api.rpc.runtime-shut-down",
"workflow-api.rpc.set-state-without-execution",
"workflow-api.rpc.set-process-new-status",
"workflow-api.designer.get",
"workflow-api.rpc.log-debug-if-logger-exists",
"workflow-api.tenant-readiness",
"workflow-api.data.processes.approvals.get-collection",
"workflow-api.data.processes.inbox-entries.get-collection",
"workflow-api.data.schemes.create-collection",
"workflow-api.rpc.log-error-if-logger-exists",
"workflow-api.rpc.check-all-subprocesses-completed",
"workflow-api.rpc.get-process-status",
"workflow-api.data.processes.parameters.delete-collection",
"workflow-api.rpc.get-available-commands",
"workflow-api.rpc.resume",
"workflow-api.rpc.get-process-instance",
"workflow-api.data.runtimes.get-collection",
"workflow-api.rpc.pre-execute",
"workflow-api.rpc.log-error",
"workflow-api.search.processes.transitions",
"workflow-api.data.global-parameters.get",
"workflow-api.data.processes.inbox-entries.get",
"workflow-api.data.processes.timers.get",
"workflow-api.search.runtimes",
"workflow-api.rpc.delete-all-subprocesses",
"workflow-api.rpc.get-available-states-to-set-by-scheme-code",
"workflow-api.rpc.set-process-parameter",
"workflow-api.data.processes.approvals.get",
"workflow-api.liveness",
"workflow-api.data.processes.inbox-entries.delete",
"workflow-api.rpc.get-initial-state",
"workflow-api.rpc.bulk-execute-command",
"workflow-api.rpc.get-process-history",
"workflow-api.data.schemes.create",
"workflow-api.search.schemes",
"workflow-api.rpc.get-scheme-codes",
"workflow-api.data.schemes.update",
"workflow-api.data.schemes.delete",
"workflow-api.data.processes.timers.delete",
"workflow-api.rpc.get-initial-commands",
"workflow-api.data.processes.timers.create",
"workflow-api.data.processes.get",
"workflow-api.data.processes.timers.create-collection",
"workflow-api.rpc.bulk-get-available-commands",
"workflow-api.data.global-parameters.delete-collection",
"workflow-api.rpc.bulk-is-process-exists",
"workflow-api.rpc.set-scheme-is-obsolete",
"workflow-api.data.processes.transitions.delete",
"workflow-api.rpc.get-current-activity-name",
"workflow-api.data.processes.parameters.create-collection",
"workflow-api.rpc.log-info-if-logger-exists",
"workflow-api.rpc.runtime-start",
"workflow-api.search.processes.approvals",
"workflow-api.rpc.create-instance",
"workflow-api.data.processes.parameters.create",
"workflow-api.search.statuses",
"workflow-api.data.global-parameters.delete",
"workflow-api.data.global-parameters.update",
"workflow-api.rpc.log-info",
"workflow-api.rpc.execute-command",
"workflow-api.rpc.bulk-delete-instance",
"workflow-api.rpc.is-process-exists",
"workflow-api.search.processes.inbox-entries",
"workflow-api.data.processes.get-collection",
"workflow-api.rpc.get-process-history-count"
]'
	);
END
GO



