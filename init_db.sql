-- ============================================================
-- init_db.sql
-- Oracle 18c 数据库初始化脚本
-- 根据A组数据库关系图自动生成
-- ============================================================

-- 第一步：建所有主表（无外键依赖）
-- ============================================================

CREATE TABLE "User" (
    UserID       NUMBER        NOT NULL,
    Username     VARCHAR2(50),
    PasswordHash VARCHAR2(255),
    UserCode     VARCHAR2(50),
    Credit       NUMBER,
    Status       VARCHAR2(20),
    CONSTRAINT PK_User PRIMARY KEY (UserID)
);

CREATE TABLE Role (
    RoleID   NUMBER       NOT NULL,
    RoleName VARCHAR2(50),
    CONSTRAINT PK_Role PRIMARY KEY (RoleID)
);

CREATE TABLE EmailCode (
    EmailCodeID NUMBER        NOT NULL,
    Email       VARCHAR2(100),
    Code        VARCHAR2(10),
    SendTime    TIMESTAMP,
    ExpireTime  TIMESTAMP,
    IsUsed      CHAR(1),
    CONSTRAINT PK_EmailCode PRIMARY KEY (EmailCodeID)
);

CREATE TABLE PostTag (
    TagID      NUMBER       NOT NULL,
    TagName    VARCHAR2(50),
    CreateTime TIMESTAMP,
    CONSTRAINT PK_PostTag PRIMARY KEY (TagID)
);

-- 第二步：建依赖User的表
-- ============================================================

CREATE TABLE Wallet (
    WalletID    NUMBER        NOT NULL,
    Balance     NUMBER,
    PayPassword VARCHAR2(255),
    UserID      NUMBER,
    CONSTRAINT PK_Wallet PRIMARY KEY (WalletID),
    CONSTRAINT FK_Wallet_User FOREIGN KEY (UserID) REFERENCES "User"(UserID)
);

CREATE TABLE Forum (
    ForumID    NUMBER        NOT NULL,
    ForumName  VARCHAR2(100),
    Description VARCHAR2(500),
    Status     VARCHAR2(20),
    CreateTime TIMESTAMP,
    CreatorID  NUMBER,
    CONSTRAINT PK_Forum PRIMARY KEY (ForumID),
    CONSTRAINT FK_Forum_User FOREIGN KEY (CreatorID) REFERENCES "User"(UserID)
);

CREATE TABLE UserRole (
    UserID NUMBER NOT NULL,
    RoleID NUMBER NOT NULL,
    CONSTRAINT PK_UserRole PRIMARY KEY (UserID, RoleID),
    CONSTRAINT FK_UserRole_User FOREIGN KEY (UserID) REFERENCES "User"(UserID),
    CONSTRAINT FK_UserRole_Role FOREIGN KEY (RoleID) REFERENCES Role(RoleID)
);

CREATE TABLE FriendShip (
    FriendshipID NUMBER       NOT NULL,
    UserID       NUMBER,
    FriendID     NUMBER,
    Status       VARCHAR2(20),
    CreateTime   TIMESTAMP,
    UpdateTime   TIMESTAMP,
    CONSTRAINT PK_FriendShip PRIMARY KEY (FriendshipID),
    CONSTRAINT FK_FriendShip_User   FOREIGN KEY (UserID)   REFERENCES "User"(UserID),
    CONSTRAINT FK_FriendShip_Friend FOREIGN KEY (FriendID) REFERENCES "User"(UserID)
);

CREATE TABLE CreditAdjustment (
    CreditAdjustmentID NUMBER        NOT NULL,
    UserID             NUMBER,
    Description        VARCHAR2(500),
    ChangePoints       NUMBER,
    AdjustTime         TIMESTAMP,
    CONSTRAINT PK_CreditAdjustment PRIMARY KEY (CreditAdjustmentID),
    CONSTRAINT FK_CreditAdj_User FOREIGN KEY (UserID) REFERENCES "User"(UserID)
);

CREATE TABLE FavoriteFolder (
    FolderID   NUMBER        NOT NULL,
    FolderName VARCHAR2(100),
    CreateTime TIMESTAMP,
    UserID     NUMBER,
    CONSTRAINT PK_FavoriteFolder PRIMARY KEY (FolderID),
    CONSTRAINT FK_FavFolder_User FOREIGN KEY (UserID) REFERENCES "User"(UserID)
);

CREATE TABLE Product (
    ProductID   NUMBER        NOT NULL,
    Title       VARCHAR2(200),
    Description VARCHAR2(4000),
    Price       NUMBER,
    Stock       NUMBER,
    Status      VARCHAR2(20),
    PublishTime TIMESTAMP,
    UserID      NUMBER,
    CONSTRAINT PK_Product PRIMARY KEY (ProductID),
    CONSTRAINT FK_Product_User FOREIGN KEY (UserID) REFERENCES "User"(UserID)
);

CREATE TABLE AuditRecord (
    AuditID     NUMBER        NOT NULL,
    TargetType  VARCHAR2(20),
    TargetID    NUMBER,
    TriggerWord VARCHAR2(200),
    Status      VARCHAR2(20),
    CreateTime  TIMESTAMP,
    AuditorID   NUMBER,
    CONSTRAINT PK_AuditRecord PRIMARY KEY (AuditID),
    CONSTRAINT FK_AuditRecord_User FOREIGN KEY (AuditorID) REFERENCES "User"(UserID)
);

CREATE TABLE PrivateMessage (
    MessageID  NUMBER        NOT NULL,
    Content    VARCHAR2(4000),
    SendTime   TIMESTAMP,
    IsRead     CHAR(1),
    ReceiverID NUMBER,
    SenderID   NUMBER,
    CONSTRAINT PK_PrivateMessage PRIMARY KEY (MessageID),
    CONSTRAINT FK_PrvMsg_Receiver FOREIGN KEY (ReceiverID) REFERENCES "User"(UserID),
    CONSTRAINT FK_PrvMsg_Sender   FOREIGN KEY (SenderID)   REFERENCES "User"(UserID)
);

-- 第三步：建依赖Forum的表
-- ============================================================

CREATE TABLE Post (
    PostID     NUMBER        NOT NULL,
    Title      VARCHAR2(200),
    Content    CLOB,
    HeatScore  NUMBER,
    LikeCount  NUMBER,
    ViewCount  NUMBER,
    CreateTime TIMESTAMP,
    UpdateTime TIMESTAMP,
    Status     VARCHAR2(20),
    UserID     NUMBER,
    ForumID    NUMBER,
    CONSTRAINT PK_Post PRIMARY KEY (PostID),
    CONSTRAINT FK_Post_User  FOREIGN KEY (UserID)  REFERENCES "User"(UserID),
    CONSTRAINT FK_Post_Forum FOREIGN KEY (ForumID) REFERENCES Forum(ForumID)
);

CREATE TABLE ForumManager (
    ForumID NUMBER NOT NULL,
    UserID  NUMBER NOT NULL,
    CONSTRAINT PK_ForumManager PRIMARY KEY (ForumID, UserID),
    CONSTRAINT FK_ForumMgr_Forum FOREIGN KEY (ForumID) REFERENCES Forum(ForumID),
    CONSTRAINT FK_ForumMgr_User  FOREIGN KEY (UserID)  REFERENCES "User"(UserID)
);

-- 第四步：建依赖Post的表
-- ============================================================

CREATE TABLE PostComment (
    CommentID       NUMBER        NOT NULL,
    Content         VARCHAR2(4000),
    Status          VARCHAR2(20),
    CreateTime      TIMESTAMP,
    PostID          NUMBER,
    UserID          NUMBER,
    ParentCommentID NUMBER,
    CONSTRAINT PK_PostComment PRIMARY KEY (CommentID),
    CONSTRAINT FK_PostCmt_Post          FOREIGN KEY (PostID)          REFERENCES Post(PostID),
    CONSTRAINT FK_PostCmt_User          FOREIGN KEY (UserID)          REFERENCES "User"(UserID),
    CONSTRAINT FK_PostCmt_ParentComment FOREIGN KEY (ParentCommentID) REFERENCES PostComment(CommentID)
);

CREATE TABLE PostLike (
    LikeID     NUMBER NOT NULL,
    PostID     NUMBER,
    UserID     NUMBER,
    CreateTime TIMESTAMP,
    CONSTRAINT PK_PostLike PRIMARY KEY (LikeID),
    CONSTRAINT FK_PostLike_Post FOREIGN KEY (PostID) REFERENCES Post(PostID),
    CONSTRAINT FK_PostLike_User FOREIGN KEY (UserID) REFERENCES "User"(UserID)
);

CREATE TABLE TagPost (
    PostID NUMBER NOT NULL,
    TagID  NUMBER NOT NULL,
    CONSTRAINT PK_TagPost PRIMARY KEY (PostID, TagID),
    CONSTRAINT FK_TagPost_Post FOREIGN KEY (PostID) REFERENCES Post(PostID),
    CONSTRAINT FK_TagPost_Tag  FOREIGN KEY (TagID)  REFERENCES PostTag(TagID)
);

CREATE TABLE FolderPost (
    PostID   NUMBER NOT NULL,
    FolderID NUMBER NOT NULL,
    CONSTRAINT PK_FolderPost PRIMARY KEY (FolderID, PostID),
    CONSTRAINT FK_FolderPost_Post   FOREIGN KEY (PostID)   REFERENCES Post(PostID),
    CONSTRAINT FK_FolderPost_Folder FOREIGN KEY (FolderID) REFERENCES FavoriteFolder(FolderID)
);

-- 第五步：建依赖Product的表
-- ============================================================

CREATE TABLE Transaction (
    TransactionID     NUMBER        NOT NULL,
    TransactionAmount NUMBER,
    TransactionStatus VARCHAR2(20),
    CreateTime        TIMESTAMP,
    PayTime           TIMESTAMP,
    UserID            NUMBER,
    ProductID         NUMBER,
    CONSTRAINT PK_Transaction PRIMARY KEY (TransactionID),
    CONSTRAINT FK_Trans_User    FOREIGN KEY (UserID)    REFERENCES "User"(UserID),
    CONSTRAINT FK_Trans_Product FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- 第六步：建依赖Transaction的表
-- ============================================================

CREATE TABLE DisputeTicket (
    TicketID      NUMBER        NOT NULL,
    Reason        VARCHAR2(500),
    Status        VARCHAR2(20),
    CreateTime    TIMESTAMP,
    AssignTime    TIMESTAMP,
    TransactionID NUMBER,
    UserID        NUMBER,
    CONSTRAINT PK_DisputeTicket PRIMARY KEY (TicketID),
    CONSTRAINT FK_Dispute_Transaction FOREIGN KEY (TransactionID) REFERENCES Transaction(TransactionID),
    CONSTRAINT FK_Dispute_User        FOREIGN KEY (UserID)        REFERENCES "User"(UserID)
);

CREATE TABLE Notification (
    NotificationID NUMBER        NOT NULL,
    Type           VARCHAR2(50),
    Title          VARCHAR2(200),
    Content        VARCHAR2(4000),
    CreateTime     TIMESTAMP,
    TransactionID  NUMBER,
    UserID         NUMBER,
    CONSTRAINT PK_Notification PRIMARY KEY (NotificationID),
    CONSTRAINT FK_Notif_Transaction FOREIGN KEY (TransactionID) REFERENCES Transaction(TransactionID),
    CONSTRAINT FK_Notif_User        FOREIGN KEY (UserID)        REFERENCES "User"(UserID)
);

-- 第七步：建依赖DisputeTicket和Wallet的表
-- ============================================================

CREATE TABLE ArbitrationResult (
    ResultID        NUMBER        NOT NULL,
    Decision        VARCHAR2(500),
    RefundAmount    NUMBER,
    CreateTime      TIMESTAMP,
    DisputeTicketID NUMBER,
    WalletID        NUMBER,
    CONSTRAINT PK_ArbitrationResult PRIMARY KEY (ResultID),
    CONSTRAINT FK_Arb_DisputeTicket FOREIGN KEY (DisputeTicketID) REFERENCES DisputeTicket(TicketID),
    CONSTRAINT FK_Arb_Wallet        FOREIGN KEY (WalletID)        REFERENCES Wallet(WalletID)
);

-- ============================================================
-- 完成
-- ============================================================
COMMIT;
