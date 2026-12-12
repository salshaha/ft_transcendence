*This project has been created as part of the 42 curriculum by fmaaita, hmeltaha, haleassa, salshaha.*

# ft_transcendence

## Table of Contents

- [Description](#description)
- [Team Information](#team-information)
- [Project Management](#project-management)
- [Instructions](#instructions)
- [Technical Stack](#technical-stack)
- [System Architecture](#system-architecture)
- [Project Structure](#project-structure)
- [Database Schema](#database-schema)
- [Features List](#features-list)
- [Modules](#modules)
- [Security](#security)
- [Microsoft Integration](#microsoft-integration)
- [Development Workflow](#development-workflow)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Individual Contributions](#individual-contributions)
- [Resources](#resources)

---

## Description

**ft_transcendence** is a full-stack university project management and collaborative team-building platform designed to improve how students, instructors, and administrators manage academic group projects.

The platform addresses the difficulties students encounter when finding suitable teammates, organizing project responsibilities, communicating with team members, and tracking academic project progress. It also provides instructors with centralized tools for supervising projects, managing teams, evaluating submissions, and assessing individual student performance.

The application supports three primary user roles:

- **Students:** Discover classmates, manage personal profiles and skills, form project teams, communicate with teammates, manage tasks, submit projects, and receive feedback and grades.
- **Instructors:** Manage courses and projects, define project requirements, supervise teams, monitor student progress, evaluate submissions, and publish grades.
- **Administrators:** Manage platform users and courses, monitor system activity, access analytical dashboards, and perform administrative data operations.

### Key Features

- Secure authentication and role-based access control.
- Student profiles and skill management.
- Course and project management.
- Team formation and collaboration.
- Task assignment and progress tracking.
- Real-time team messaging and user presence.
- Friend requests and friendship management.
- Project submissions and file attachments.
- Student grading and peer evaluation.
- Administrative dashboards and analytics.
- Data import and export.
- Microsoft Entra ID authentication and educational roster synchronization.
- Web Application Firewall using ModSecurity and OWASP Core Rule Set.
- Centralized secrets management using HashiCorp Vault.
- Containerized deployment and automated evaluator setup.

The application uses React, Flask, PostgreSQL, WebSockets, Docker Compose, Nginx, ModSecurity, and HashiCorp Vault.

---

## Team Information

| Team Member | 42 Login | Assigned Roles | Responsibilities |
|---|---|---|---|
| Fatima Maaita | `fmaaita` | Product Owner, Developer | Product requirements, acceptance criteria, frontend development, database coordination, and system integration. |
| Sarah | `TODO` | Project Manager, Developer | Project planning, task coordination, progress tracking, backend development, and authorization. |
| Heba | `TODO` | Technical Lead, Developer | Technical architecture, coding standards, backend development, authentication, and security. |
| Additional team members, if applicable | `TODO` | `TODO` | `TODO` |

### Product Owner (PO)

The Product Owner is responsible for defining the product vision, prioritizing features, establishing acceptance criteria, and ensuring that the implemented functionality addresses the intended user requirements.

### Project Manager (PM)

The Project Manager coordinates development activities, distributes tasks, monitors progress, manages dependencies, and identifies blockers throughout the development lifecycle.

### Technical Lead (TL)

The Technical Lead oversees architectural decisions, establishes technical standards, coordinates code reviews, and ensures consistency, maintainability, and security across the application.

### Developers

All developers participate in implementing assigned features, testing functionality, reviewing code, resolving defects, and maintaining project documentation.

---

## Project Management

### Development Approach

The project follows an iterative and incremental development approach. Functionality is divided into development phases, with each phase focusing on specific application requirements.

The initial development phase focused on establishing the application's foundations:

- Repository organization and architecture.
- Database design and integration.
- Authentication and authorization.
- Frontend layouts and navigation.
- Student and instructor dashboards.
- Frontend and backend integration.

Subsequent development expanded the platform to include:

- Course and project management.
- Team formation.
- Task management and collaboration.
- Real-time communication.
- Project submissions and grading.
- Administrative functionality.
- Microsoft integration.
- Infrastructure security and deployment.
- Analytics and reporting.

### Task Distribution

Development tasks are divided into functional workstreams, allowing team members to work in parallel while coordinating shared dependencies.

These workstreams include:

- Frontend development.
- Backend development.
- Database design and migrations.
- Authentication and authorization.
- Real-time communication.
- Infrastructure and security.
- Testing and integration.
- Documentation.

Tasks involving shared database models, API contracts, or architectural components are coordinated to reduce integration conflicts.

### Project Management Tools

| Tool | Purpose |
|---|---|
| GitHub | Source code management, branches, commits, pull requests, and code review. |
| Google Drive | Shared project documentation and planning materials. |
| Google Docs | Meeting documentation, development plans, task assignments, and acceptance criteria. |
| Markdown | Technical documentation, development rules, and setup instructions. |

### Communication

The team uses meetings and shared planning documents to discuss requirements, distribute responsibilities, review progress, and resolve technical blockers.

Additional communication channels: `TODO_CONFIRM_COMMUNICATION_CHANNELS`.

### Version Control Strategy

The project uses a feature-based Git branching strategy.

The `main` branch represents the integrated project baseline. New features, bug fixes, tests, and documentation changes are developed in separate branches and integrated through pull requests.

Changes should be reviewed and tested before being merged.

---

## Instructions

### 1. Prerequisites

The recommended method for running the application is Docker Compose.

The following tools must be installed on the host machine:

| Requirement | Purpose |
|---|---|
| Git | Clone and manage the repository. |
| Docker Engine or Docker Desktop | Build and execute application containers. |
| Docker Compose v2 plugin | Manage the multi-container application. |
| Bash | Execute the automated evaluator setup script. |
| curl | Verify application availability and health endpoints. |
| iproute2 (`ss`) or `lsof` | Verify that the configured application port is available. |
| Internet connection | Download container images and dependencies during the initial build. |
| Writable home directory | Securely store Vault initialization and recovery material. |

Verify the required installations:

```bash
git --version
docker --version
docker compose version
docker info
bash --version
curl --version
```

On Ubuntu or Debian, missing command-line utilities can be installed using:

```bash
sudo apt update
sudo apt install git curl iproute2
```

Docker Engine and the Docker Compose plugin must also be installed and configured.

The Docker daemon must be running and accessible to the current user.

Python, Node.js, npm, PostgreSQL, Nginx, and Vault do not need to be installed directly on the host when using the recommended Docker-based setup.

### 2. Clone the Repository

Clone the repository from github or from intra
Enter the project directory:

```bash
cd ft_transcendence
```

### 3. First-Time Evaluator Setup

From the repository root, execute:

```bash
MICROSOFT_CLIENT_SECRET=<secert-id> bash scripts/evaluator-setup.sh
```

This is the recommended method for both evaluators and developers starting the application for the first time.

The script automatically performs the following operations:

1. Checks system requirements and required repository files.
2. Creates the `.env` configuration file if it does not already exist.
3. Prepares the protected Vault recovery directory.
4. Validates Docker Compose configuration and application port availability.
5. Builds the frontend and backend Docker images.
6. Starts Vault and performs initialization or unsealing.
7. Starts PostgreSQL and Vault Agent.
8. Verifies database connectivity.
9. Applies and verifies Alembic database migrations.
10. Seeds the database with demonstration data.
11. Starts the complete application.
12. Verifies application health, database schema, and Vault secret accessibility.

The setup script preserves existing configuration files and persistent database volumes.

After successful execution, open:

**http://localhost:8080**

The backend health endpoint is available at:

**http://localhost:8080/api/healthz**

Verify the application using:

```bash
curl -f http://localhost:8080/api/healthz
```

Check container status:

```bash
docker compose ps
```

### 4. Demo Accounts

The evaluator setup script automatically populates the database with demonstration data, including:

- 100 student accounts.
- 5 instructor accounts.
- At least 10 demo courses containing projects.

The following accounts can be used to evaluate the application:

| Role | Email | Password |
|---|---|---|
| Student | `student1@example.com` | `Password123!` |
| Instructor | `instructor1@example.com` | `Password123!` |
| Instructor | `admin@example.com` | `AdminPass123!` |

These credentials are intended exclusively for local development and evaluation.

The demonstration seeder resets the passwords of its demo accounts when executed.

Administrator accounts are not automatically created by the demonstration seeder.

### 5. Create an Administrator Account

After successfully starting the application, create an administrator account using the backend CLI:

```bash
docker compose exec backend python -m flask --app run create-admin
```

Follow the interactive prompts to provide the administrator credentials.

To provision an instructor account:

```bash
docker compose exec backend python -m flask --app run create-instructor
```

Public registration creates student accounts only. Instructor and administrator accounts must be explicitly provisioned.

### 6. Environment Configuration

The project includes an `.env.example` file containing the supported environment configuration.

The evaluator setup script automatically creates `.env` when it is absent.

For manual configuration:

```bash
cp -n .env.example .env
chmod 600 .env
```

The following are important configuration variables:

| Variable | Purpose |
|---|---|
| `POSTGRES_DB` | PostgreSQL database name. |
| `POSTGRES_USER` | PostgreSQL username. |
| `POSTGRES_HOST` | Database hostname for applicable configurations. |
| `POSTGRES_PORT` | PostgreSQL port. |
| `WAF_HTTP_PORT` | Host port exposed by the web gateway. |
| `WAF_PUBLIC_ORIGIN` | Browser-facing application origin. |
| `WAF_BIND_ADDRESS` | Host address on which the gateway listens. |
| `WAF_SERVER_NAME` | Nginx server name. |
| `VAULT_AGENT_UID` | Vault Agent credential file owner UID. |
| `VAULT_AGENT_GID` | Vault Agent credential file owner GID. |
| `EVALUATOR_VAULT_RECOVERY_DIR` | Optional custom Vault recovery directory. |
| `MICROSOFT_CLIENT_ID` | Microsoft Entra application client ID. |
| `MICROSOFT_TENANT_ID` | Microsoft Entra tenant configuration. |
| `SESSION_COOKIE_SECURE` | Controls whether session cookies require HTTPS. |
| `SESSION_LIFETIME_DAYS` | Session lifetime configuration. |
| `STORAGE_BACKEND` | Application file storage backend. |
| `STORAGE_ROOT` | File storage directory. |

Example local gateway configuration:

```dotenv
WAF_PUBLIC_ORIGIN=http://localhost:8080
WAF_BIND_ADDRESS=127.0.0.1
WAF_HTTP_PORT=8080
WAF_SERVER_NAME=localhost

SESSION_COOKIE_SECURE=false
SESSION_LIFETIME_DAYS=14
```

If port `8080` is unavailable, change both the port and public origin:

```dotenv
WAF_HTTP_PORT=8081
WAF_PUBLIC_ORIGIN=http://localhost:8081
```

Then rerun:

```bash
MICROSOFT_CLIENT_SECRET=<secert-id> bash scripts/evaluator-setup.sh
```

**Important:**

- Never commit `.env`.
- Never commit real passwords, tokens, API keys, or recovery material.
- Application secrets in the Docker deployment are managed through HashiCorp Vault.
- Do not place application secrets in `.env` when using the Compose deployment.
- The `DATABASE_URL` variable is intended for applicable non-Compose backend configurations.

### 7. Stopping and Restarting the Application

Stop the application while preserving persistent data:

```bash
docker compose down
```

Restart the application:

```bash
MICROSOFT_CLIENT_SECRET=<secert-id> bash scripts/evaluator-setup.sh
```

The evaluator script is recommended when restarting because Vault may require unsealing following a container or host restart.

View service logs:

```bash
docker compose logs -f
```

View logs for individual services:

```bash
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f postgres
docker compose logs -f vault
docker compose logs -f waf
```

Do not execute the following command unless intentionally deleting persistent application data:

```bash
docker compose down -v
```

Removing persistent volumes may delete database records, stored files, or Vault data.

---

## Technical Stack

### Frontend

| Technology | Version / Constraint | Purpose |
|---|---|---|
| Node.js | 20 | JavaScript runtime used during frontend development and builds. |
| React | ^18.3.1 | Component-based user interface development. |
| React DOM | ^18.3.1 | Rendering React components in the browser. |
| Vite | ^6.4.4 | Frontend development server and build tooling. |
| Tailwind CSS | ^4.3.5 | Utility-based styling and responsive layouts. |
| Socket.IO Client | ^4.8.4 | Real-time client-server communication. |
| Vite React Plugin | ^4.3.1 | React integration with Vite. |
| Vitest | ^2.1.9 | Frontend automated testing. |
| React Testing Library | ^16.3.3 | React component testing. |
| jsdom | ^25.0.1 | Browser-like environment for frontend tests. |

The complete frontend dependency configuration is available in:

- [fe/package.json](fe/package.json)
- [fe/package-lock.json](fe/package-lock.json)

### Backend

| Technology / Dependency | Version / Constraint | Purpose |
|---|---|---|
| Python | 3.11 | Backend programming language. |
| Flask | Defined in requirements.txt | Web application framework and API implementation. |
| Flask-SQLAlchemy | Defined in requirements.txt | ORM integration with Flask. |
| SQLAlchemy | Transitive dependency | Object-relational mapping and database operations. |
| Flask-Migrate | Defined in requirements.txt | Database migration management. |
| Alembic | Transitive dependency | Database schema versioning. |
| psycopg2-binary | Defined in requirements.txt | PostgreSQL database adapter. |
| Werkzeug | Defined in requirements.txt | HTTP utilities and password hashing. |
| python-dotenv | Defined in requirements.txt | Environment configuration. |
| email-validator | Defined in requirements.txt | Email address validation. |
| Flask-CORS | Defined in requirements.txt | Cross-origin resource sharing configuration. |
| Flask-SocketIO | Defined in requirements.txt | Real-time bidirectional communication. |
| Flask-Sock | Defined in requirements.txt | WebSocket endpoint support. |
| simple-websocket | Defined in requirements.txt | WebSocket protocol support. |
| Flask-Limiter[redis] | >=3.8, <5 | API request rate limiting. |
| MSAL | >=1.30.0 | Microsoft identity authentication. |
| Requests | >=2.31.0 | HTTP requests to external services. |
| Cryptography | >=42.0.0 | Encryption and cryptographic operations. |
| HVAC | >=2.3.0, <3 | HashiCorp Vault integration. |
| ReportLab | >=4.2, <5 | PDF report generation. |

The authoritative backend dependency list is available in:

[be/requirements.txt](be/requirements.txt)

### Database

| Technology | Version | Purpose |
|---|---|---|
| PostgreSQL | 17 | Persistent relational database. |
| SQLAlchemy | Defined through backend dependencies | Database abstraction and ORM. |
| Alembic | Defined through backend dependencies | Schema migration and version control. |

### Infrastructure and Security

| Technology | Version / Configuration | Purpose |
|---|---|---|
| Docker | Host installation | Application containerization. |
| Docker Compose | v2 | Multi-container orchestration. |
| Nginx | Defined by gateway image | Reverse proxy and application gateway. |
| ModSecurity | Defined by gateway image | Web Application Firewall. |
| OWASP Core Rule Set | 4.25.2 | Web application attack detection rules. |
| HashiCorp Vault | 2.2.2 | Centralized application secrets management. |
| Vault Agent | 2.2.2 | Automated Vault authentication and restricted secret access. |
| Redis | Optional external service | Distributed rate-limit storage when configured. |
| Bash | Host installation | Automated deployment and infrastructure scripts. |

Redis is not a mandatory standalone service in the default deployment.

### Justification of Technical Choices

#### React

React provides a reusable component-based architecture that simplifies the development of complex dashboards and interactive user interfaces.

Its component model allows common functionality to be shared across student, instructor, and administrator interfaces.

#### Flask

Flask was selected because it provides a lightweight and flexible backend framework without imposing unnecessary architectural restrictions.

The application uses Flask blueprints, services, and models to separate routing, business logic, and database operations.

#### PostgreSQL

PostgreSQL was selected because the application contains highly relational data, including users, courses, enrollments, projects, teams, tasks, submissions, and grades.

PostgreSQL provides:

- Referential integrity.
- ACID-compliant transactions.
- Foreign key constraints.
- Relational queries.
- Structured data types.
- Reliable concurrent database operations.
- Persistent storage.

These capabilities are particularly important when managing academic records and relationships between multiple user roles.

#### SQLAlchemy and Alembic

SQLAlchemy provides an abstraction layer between Python application objects and PostgreSQL tables.

Alembic ensures that database schema changes are version-controlled, reproducible, and consistently applied across development and evaluation environments.

#### WebSockets and Socket.IO

Real-time communication allows users to receive updates without continuously polling the backend.

These technologies support collaborative features such as team messaging, online presence, and administrative analytics updates.

#### Docker Compose

Docker Compose provides a consistent execution environment by packaging application components and their dependencies into isolated containers.

This reduces configuration differences between team members' machines and simplifies evaluator setup.

#### Nginx, ModSecurity, and OWASP CRS

Nginx provides a centralized entry point for incoming application traffic.

ModSecurity and OWASP CRS inspect incoming HTTP requests and provide protection against common web application attack patterns.

#### HashiCorp Vault

Vault provides centralized and isolated management of sensitive application configuration.

Instead of storing application credentials directly in source code or distributing them through environment files, the backend retrieves authorized secrets through Vault Agent.

---

## System Architecture

The application follows a multi-tier architecture consisting of a presentation layer, application layer, persistence layer, and security infrastructure.

```text
                         Browser
                            |
                            v
               +-------------------------+
               | Nginx / ModSecurity WAF |
               |       OWASP CRS         |
               +------------+------------+
                            |
              +-------------+-------------+
              |                           |
              v                           v
      +---------------+           +---------------+
      | React / Vite  |           | Flask Backend |
      |   Frontend    |           | REST / WS API |
      +---------------+           +-------+-------+
                                          |
                           +--------------+--------------+
                           |                             |
                           v                             v
                   +---------------+             +---------------+
                   |  SQLAlchemy   |             |  Vault Agent  |
                   +-------+-------+             +-------+-------+
                           |                             |
                           v                             v
                   +---------------+             +---------------+
                   |  PostgreSQL   |             |HashiCorp Vault|
                   +---------------+             +---------------+
```

### Application Services

| Service | Responsibility |
|---|---|
| `waf` | Browser-facing gateway, reverse proxy, and request filtering. |
| `frontend` | React user interface served through Vite. |
| `backend` | Flask APIs, authentication, authorization, and business logic. |
| `postgres` | Persistent relational database. |
| `vault` | Centralized secret storage. |
| `vault-init` | Vault initialization, unsealing, and credential provisioning. |
| `vault-agent` | AppRole authentication and restricted backend secret access. |

Only the web gateway is published to the host by default.

The frontend, backend, database, and Vault infrastructure communicate through private Docker networks.

### Backend Architecture

The backend follows a layered architecture:

```text
HTTP / WebSocket Request
          |
          v
       Routes
          |
          v
      Services
          |
          v
       Models
          |
          v
     SQLAlchemy
          |
          v
     PostgreSQL
```

- **Routes:** Receive requests, validate request context, and return responses.
- **Services:** Implement business logic and coordinate database operations.
- **Models:** Define persistent entities and relationships.
- **Database:** Stores application records and enforces relational integrity.

### API Organization

| API Prefix | Responsibility |
|---|---|
| `/api/auth` | Registration, authentication, password reset, and session management. |
| `/auth` | External authentication callbacks. |
| `/api/student` | Student-specific functionality. |
| `/api/students` | Student-related resources. |
| `/api/instructor` | Instructor-specific functionality. |
| `/api/admin` | Administrative operations and analytics. |
| `/api/presence` | User presence functionality. |
| `/api` | Shared application resources and health endpoints. |
| `/ws/admin-analytics` | Administrative analytics WebSocket endpoint. |

---

## Project Structure

```text
ft_transcendence/
|
|-- be/
|   |-- app/
|   |   |-- auth/
|   |   |-- models/
|   |   |-- routes/
|   |   |-- services/
|   |   |-- utils/
|   |   |-- config.py
|   |   `-- __init__.py
|   |-- migrations/
|   |-- tests/
|   |-- Dockerfile
|   |-- requirements.txt
|   |-- seed_demo.py
|   `-- run.py
|
|-- fe/
|   |-- src/
|   |   |-- assets/
|   |   |-- components/
|   |   |-- hooks/
|   |   |-- layouts/
|   |   |-- pages/
|   |   `-- services/
|   |-- Dockerfile
|   |-- package.json
|   `-- package-lock.json
|
|-- db/
|
|-- docs/
|   |-- Architecture.md
|   |-- api-naming-rules.md
|   |-- database-migration.md
|   |-- foundations.md
|   |-- git-rules.md
|   |-- rules.md
|   `-- waf.md
|
|-- scripts/
|   `-- evaluator-setup.sh
|
|-- vault/
|   |-- policies/
|   |-- agent.hcl
|   |-- vault.hcl
|   |-- auto-unseal.sh
|   `-- configure-vault.sh
|
|-- waf/
|   |-- nginx/
|   |-- modsecurity.env
|   `-- modsecurity-override.conf.template
|
|-- docker-compose.yml
|-- Makefile
|-- .env.example
|-- .gitignore
`-- README.md
```

---

## Database Schema

The application uses a relational PostgreSQL database managed through SQLAlchemy models and Alembic migrations.

The schema supports authentication, academic management, collaboration, grading, file management, and administrative analytics.

### Entity Relationship Diagram

The following diagram represents the principal database relationships.

```mermaid
erDiagram
    USERS ||--o{ COURSES : instructs
    USERS ||--o{ COURSE_ENROLLMENTS : enrolls
    COURSES ||--o{ COURSE_ENROLLMENTS : contains
    COURSES ||--o{ PROJECTS : contains

    PROJECTS ||--o{ TEAMS : contains
    USERS ||--o{ TEAMS : leads
    USERS ||--o{ TEAM_MEMBERS : joins
    TEAMS ||--o{ TEAM_MEMBERS : contains

    TEAMS ||--o{ TASKS : manages
    USERS ||--o{ TASKS : assigned_to

    USERS ||--o{ STUDENT_SKILLS : possesses
    SKILLS ||--o{ STUDENT_SKILLS : references
    USERS ||--o{ STUDENT_GPA : records

    USERS ||--o{ PASSWORD_RESET_TOKENS : requests
    USERS ||--o{ FRIEND_REQUESTS : participates
    USERS ||--o{ FRIENDSHIPS : participates

    TEAMS ||--o{ TEAM_MESSAGES : contains
    USERS ||--o{ TEAM_MESSAGES : sends

    TASKS ||--o{ TASK_COMMENTS : contains
    USERS ||--o{ TASK_COMMENTS : writes

    TASKS ||--o{ TASK_ATTACHMENTS : contains
    USERS ||--o{ TASK_ATTACHMENTS : uploads

    TEAMS ||--o{ SUBMISSIONS : submits
    USERS ||--o{ SUBMISSIONS : uploads

    PROJECTS ||--o{ GRADES : receives
    USERS ||--o{ GRADES : receives
    GRADES ||--o{ GRADE_AUDITS : tracks
    USERS ||--o{ GRADE_AUDITS : modifies

    PROJECTS ||--o{ PEER_FEEDBACK : contains
    USERS ||--o{ PEER_FEEDBACK : participates

    USERS ||--o{ ACTIVITY_EVENTS : generates
```

### Database Tables

| Table | Key Fields and Data Types | Description |
|---|---|---|
| `users` | `id` BIGINT, `email` VARCHAR, `password_hash` TEXT, `role` VARCHAR | Stores student, instructor, and administrator accounts. |
| `courses` | `id` PK, `instructor_id` FK, `name` VARCHAR, `academic_year` VARCHAR, `semester` VARCHAR | Stores academic courses and instructor assignments. |
| `course_enrollments` | `student_id` FK, `course_id` FK, `enrolled_at` timestamp | Associates students with courses. |
| `projects` | `id` PK, `course_id` FK, title, description, deadline, team-size limits INTEGER | Stores academic projects and requirements. |
| `teams` | `id` PK, `project_id` FK, `leader_id` FK, name, status | Stores project teams. |
| `team_members` | `team_id` FK, `student_id` FK, `joined_at`, `last_read_at` | Associates students with project teams. |
| `tasks` | `id` PK, `team_id` FK, `assignee_id` FK, `created_by` FK, title, status, due date | Stores team tasks and assignments. |
| `skills` | `id` PK, name, category, description, `created_by` FK | Stores available skills. |
| `student_skills` | `student_id` FK, `skill_id` FK, `proficiency_level` INTEGER | Associates students with skills and proficiency levels. |
| `student_gpa` | `student_id` FK, `gpa` NUMERIC(4,2) | Stores student GPA records. |
| `password_reset_tokens` | `id` PK, `user_id` FK, token hash, expiration and usage timestamps | Stores password reset token records. |
| `friend_requests` | `id` PK, `requester_id` FK, `recipient_id` FK, status | Stores friendship requests. |
| `friendships` | `id` PK, `user_id` FK, `friend_id` FK | Stores established friendships. |
| `team_messages` | `id` PK, `team_id` FK, `sender_id` FK, content | Stores team chat messages. |
| `task_comments` | `id` PK, `task_id` FK, `author_id` FK, body, kind | Stores comments associated with tasks. |
| `task_attachments` | `id` PK, `task_id` FK, `uploader_id` FK, file key, size BIGINT, SHA-256 checksum | Stores task attachment metadata. |
| `submissions` | `id` PK, `team_id` FK, `submitted_by` FK, file metadata | Stores project submission records. |
| `grades` | `id` PK, `student_id` FK, `project_id` FK, `grade` NUMERIC(5,2), `published` BOOLEAN | Stores student grades and feedback. |
| `grade_audits` | `id` PK, `grade_id` FK, `changed_by` FK, previous and updated grade values | Tracks grading modifications. |
| `peer_feedback` | `id` PK, `project_id` FK, student FKs, rating INTEGER, feedback TEXT, criteria JSON | Stores peer evaluation records. |
| `activity_events` | `id` PK, `actor_user_id` FK, action, entity type, entity ID, details JSON | Stores application activity for analytics and auditing. |

**PK:** Primary key.  
**FK:** Foreign key.

The complete and authoritative schema definitions are maintained in:

```text
be/app/models/
be/migrations/
```

### Database Relationships

The database contains several one-to-many and many-to-many relationships.

Examples include:

- An instructor can manage multiple courses.
- A course can contain multiple projects.
- Students can enroll in multiple courses.
- A project can contain multiple teams.
- A team can contain multiple students.
- A team can contain multiple tasks and messages.
- Students can possess multiple skills.
- Projects can have multiple student grades and peer evaluations.
- Grades can have associated audit records.

Association tables such as `course_enrollments`, `team_members`, and `student_skills` implement many-to-many relationships.

### Database Migrations

All schema modifications must be managed through Alembic migrations.

Apply existing migrations:

```bash
docker compose exec backend python -m flask --app run db upgrade heads
```

Inspect the current migration state:

```bash
docker compose exec backend python -m flask --app run db current
```

Inspect available migration heads:

```bash
docker compose exec backend python -m flask --app run db heads
```

Migration files must be committed to Git. Actual database data must not be committed.

---

## Features List

The following features are represented in the current application implementation.

Individual contributor attribution must be completed against the team's final contribution records.

### Authentication and User Management

| Feature | Description | Contributors |
|---|---|---|
| Student registration | Creates student accounts with validated credentials. | TODO |
| Login and logout | Authenticates users and manages application sessions. | TODO |
| Password reset | Supports password recovery using hashed, expiring reset tokens. | TODO |
| Role-based access control | Restricts functionality according to student, instructor, or administrator roles. | TODO |
| Profile management | Allows users to manage their personal information. | TODO |
| Profile pictures | Supports avatar uploads and storage. | TODO |
| Account provisioning | Allows authorized administrators to provision privileged accounts. | TODO |
| Microsoft authentication | Supports authentication through Microsoft Entra ID. | TODO |

### Student Features

| Feature | Description | Contributors |
|---|---|---|
| Student dashboard | Provides access to courses, projects, and student functionality. | TODO |
| Skill management | Allows students to maintain their skills and proficiency levels. | TODO |
| Course discovery | Displays courses in which the student is enrolled. | TODO |
| Classmate discovery | Allows students to discover classmates and view relevant profiles. | TODO |
| Project discovery | Displays academic projects and their requirements. | TODO |
| Team creation | Allows students to create project teams. | TODO |
| Team membership | Allows students to join, switch, or leave teams according to application rules. | TODO |
| Team leadership | Supports team leader responsibilities. | TODO |
| Project submission | Allows authorized team members to submit project files. | TODO |
| Grades and feedback | Allows students to access published grades and instructor feedback. | TODO |
| Peer evaluation | Allows students to evaluate teammates. | TODO |

### Instructor Features

| Feature | Description | Contributors |
|---|---|---|
| Instructor dashboard | Provides centralized access to instructor resources. | TODO |
| Course management | Allows instructors to access and manage assigned courses. | TODO |
| Student monitoring | Provides access to enrolled students and relevant academic information. | TODO |
| Project creation | Allows instructors to create academic projects. | TODO |
| Project requirements | Supports project descriptions, requirements, deadlines, and team-size restrictions. | TODO |
| Team monitoring | Allows instructors to inspect project teams and membership. | TODO |
| Submission review | Provides access to submitted project files. | TODO |
| Student grading | Allows instructors to assign grades and feedback. | TODO |
| Grade publication | Controls the visibility of grades to students. | TODO |
| Grade auditing | Maintains records of grading changes. | TODO |
| Microsoft roster synchronization | Imports or updates Microsoft educational classes and student enrollments. | TODO |

### Collaboration and Communication

| Feature | Description | Contributors |
|---|---|---|
| Friend requests | Allows users to send and respond to friendship requests. | TODO |
| Friendship management | Maintains established user friendships. | TODO |
| Team messaging | Enables communication between project team members. | TODO |
| Message persistence | Stores team messages in PostgreSQL. | TODO |
| User presence | Tracks user availability and online presence. | TODO |
| Task management | Allows teams to organize project work into tasks. | TODO |
| Task assignment | Assigns tasks to team members. | TODO |
| Task progress | Tracks task status and completion. | TODO |
| Task comments | Enables discussions associated with individual tasks. | TODO |
| Task attachments | Supports file attachments associated with tasks. | TODO |

### Administrator Features

| Feature | Description | Contributors |
|---|---|---|
| Administrator dashboard | Provides access to platform administration. | TODO |
| User management | Supports administrative user operations. | TODO |
| Course management | Supports administrative course operations. | TODO |
| Activity monitoring | Tracks relevant application activity. | TODO |
| Analytics dashboard | Presents platform statistics and analytical information. | TODO |
| Real-time analytics | Supports live analytics updates through WebSockets. | TODO |
| CSV reporting | Exports supported administrative data and reports. | TODO |
| PDF reporting | Generates downloadable analytical reports. | TODO |
| Data import and export | Supports administrative data transfer operations. | TODO |

### Infrastructure and Security

| Feature | Description | Contributors |
|---|---|---|
| Containerization | Packages application services using Docker. | TODO |
| Automated deployment | Provides a reproducible evaluator setup script. | TODO |
| Database migrations | Maintains version-controlled database schema changes. | TODO |
| Web Application Firewall | Inspects incoming requests using ModSecurity and OWASP CRS. | TODO |
| Secrets management | Stores sensitive application configuration in Vault. | TODO |
| Vault Agent authentication | Provides restricted backend access to application secrets. | TODO |
| CSRF protection | Protects applicable state-changing requests. | TODO |
| Rate limiting | Restricts excessive requests to protected functionality. | TODO |
| File validation | Applies configured file size and upload restrictions. | TODO |
| Health checks | Verifies the availability of application services. | TODO |

---

## Modules

The official ft_transcendence subject requires a minimum of **14 validated module points**.

Major modules are worth two points, while Minor modules are worth one point.

The following is the proposed module selection based on the current repository implementation. Final module eligibility is subject to verification against every requirement in the official subject and successful demonstration during evaluation.

### Major Modules

| Category | Module | Points | Contributors |
|---|---|---:|---|
| Web | Use a framework for both the frontend and backend | 2 | TODO |
| Web | Implement real-time features using WebSockets or similar technology | 2 | TODO |
| Web | Allow users to interact with other users | 2 | TODO |
| User Management | Standard user management and authentication | 2 | TODO |
| User Management | Advanced permissions system | 2 | TODO |
| Cybersecurity | Hardened WAF/ModSecurity and HashiCorp Vault | 2 | TODO |
| Data and Analytics | Advanced analytics dashboard with data visualization | 2 | TODO |
| | **Major module subtotal** | **14** | |

### Minor Modules

| Category | Module | Points | Contributors |
|---|---|---:|---|
| Web | Use an ORM for the database | 1 | TODO |
| User Management | Remote authentication using OAuth | 1 | TODO |
| Web | File upload and management system | 1 | TODO |
| Data and Analytics | Data export and import functionality | 1 | TODO |
| | **Minor module subtotal** | **4** | |

### Point Calculation

| Module Type | Quantity | Points per Module | Total |
|---|---:|---:|---:|
| Major | 7 | 2 | 14 |
| Minor | 4 | 1 | 4 |
| **Total proposed points** | **11** | | **18** |

- Mandatory requirement: 14 validated points.
- Potential additional points: 4.
- Total proposed module points: 18.

### Module Implementation and Justification

#### Major: Frontend and Backend Frameworks — 2 Points

**Implementation:**

- React is used to implement the frontend.
- Flask is used to implement the backend.
- The frontend uses reusable components, hooks, layouts, and service abstractions.
- The backend uses blueprints, services, models, and centralized configuration.

**Justification:**

The application contains multiple user roles, dashboards, and interconnected academic workflows. Using dedicated frontend and backend frameworks improves maintainability, modularity, and separation of concerns.

#### Major: Real-Time Features — 2 Points

**Implementation:**

- Flask-SocketIO.
- Socket.IO Client.
- Flask-Sock.
- WebSocket communication.
- Real-time team messaging.
- User presence.
- Administrative analytics updates.

**Justification:**

Project collaboration requires users to receive timely updates. Real-time communication improves coordination and reduces the need for repeated HTTP polling.

#### Major: User Interaction — 2 Points

**Implementation:**

- User profiles.
- Classmate discovery.
- Friend requests.
- Friendship management.
- Team messaging.
- Collaborative team membership.

**Justification:**

The application's primary objective is to facilitate collaboration between university students. User interaction is therefore a fundamental part of the platform rather than an isolated supplementary feature.

#### Major: Standard User Management — 2 Points

**Implementation:**

- Student registration.
- Secure password hashing.
- Authentication and session management.
- Profile editing.
- Profile pictures.
- Password recovery.
- Friendship management and user presence.

**Justification:**

Persistent user identities are required to associate academic records, projects, teams, tasks, submissions, and evaluations with individual users.

#### Major: Advanced Permissions — 2 Points

**Implementation:**

- Student, instructor, and administrator roles.
- Backend authorization checks.
- Role-restricted API endpoints.
- Resource-specific access restrictions.
- Course and team membership checks.
- Privileged account provisioning.

**Justification:**

The platform processes academic information and operations that must not be accessible to unauthorized users. Role-based and resource-specific authorization protects the integrity and confidentiality of these operations.

#### Major: WAF/ModSecurity and HashiCorp Vault — 2 Points

**Implementation:**

- Nginx reverse proxy.
- ModSecurity Web Application Firewall.
- OWASP Core Rule Set.
- Gateway request filtering.
- HashiCorp Vault secret storage.
- Vault Agent authentication using AppRole.
- Restricted Vault policies.
- Private Docker networks.
- Automated initialization and unsealing.

**Justification:**

The platform handles user credentials, academic records, uploaded files, and external authentication credentials.

A hardened web gateway and centralized secrets management reduce the application's exposure to common web attacks and credential leakage.

#### Major: Advanced Analytics Dashboard — 2 Points

**Implementation:**

- Administrative analytics interface.
- Application activity tracking.
- Analytical data visualization.
- Real-time analytics updates.
- CSV reporting.
- PDF report generation.

**Justification:**

Administrative analytics provide visibility into platform activity and academic management operations.

The dashboard allows administrators to monitor application usage and obtain structured reports.

Full module validation must include demonstrating the required interactive charts, date ranges, filters, real-time updates, and export functionality.

#### Minor: Object-Relational Mapping — 1 Point

**Implementation:**

- SQLAlchemy.
- Flask-SQLAlchemy.
- Relational models.
- Foreign key relationships.
- Alembic migrations.

**Justification:**

The application contains interconnected academic and collaboration entities. An ORM simplifies database interaction while maintaining a consistent representation of application data.

#### Minor: OAuth Authentication — 1 Point

**Implementation:**

- Microsoft Entra ID.
- Microsoft Authentication Library (MSAL).
- OAuth authorization-code flow.
- Microsoft identity linking.
- Encrypted token cache storage.

**Justification:**

Microsoft authentication allows students and instructors to access the platform using institutional accounts and provides the foundation for educational roster synchronization.

#### Minor: File Upload and Management — 1 Point

**Implementation:**

- Profile picture uploads.
- Project requirement files.
- Task attachments.
- Project submission files.
- File metadata persistence.
- File size restrictions.
- Access control for protected files.

**Justification:**

Academic project management requires students and instructors to exchange documents, project requirements, attachments, and submissions.

Centralized file handling allows these resources to remain associated with their corresponding academic entities.

#### Minor: Data Export and Import — 1 Point

**Implementation:**

- Administrative data import operations.
- Data export operations.
- CSV reporting.
- PDF report generation.

**Justification:**

Data import and export reduce manual administrative work and allow application records and analytical reports to be transferred or reviewed externally.

Full module validation must include demonstrating supported structured data formats, import validation, and bulk operations.

---

## Security

Security is implemented across multiple application and infrastructure layers.

### Authentication and Authorization

The application implements:

- Secure password hashing.
- Session-based authentication.
- Role-based access control.
- Resource-level authorization.
- Password reset tokens with expiration.
- Restricted provisioning of privileged accounts.
- Backend enforcement of authorization rules.

Authorization is enforced by the backend rather than relying exclusively on frontend navigation restrictions.

### CSRF Protection

The application implements Cross-Site Request Forgery protection for applicable authenticated requests.

The frontend API client coordinates session credentials and CSRF information when communicating with the backend.

### Rate Limiting

Flask-Limiter provides request rate limiting for protected application functionality.

The application supports configurable rate-limit storage, including Redis-backed storage when an external Redis service is configured.

### Web Application Firewall

All browser-facing application traffic passes through the Nginx gateway.

The gateway integrates:

- ModSecurity.
- OWASP Core Rule Set.
- Request inspection.
- Reverse proxy configuration.
- Security headers.
- WebSocket forwarding.

The backend and database are not directly exposed to the host.

Additional WAF documentation is available in:

[docs/waf.md](docs/waf.md)

### HashiCorp Vault

HashiCorp Vault runs in server mode using persistent storage.

The application uses Vault to manage sensitive configuration, including:

- PostgreSQL credentials.
- Flask secret key.
- Microsoft application client secret when configured.

The `vault-init` service initializes Vault when necessary and provisions the required application credentials.

The backend accesses authorized secrets through Vault Agent using AppRole authentication.

Vault Agent manages its restricted authentication token without exposing the underlying AppRole Secret ID or Vault token directly to Flask.

### Vault Recovery Material

During first-time setup, Vault recovery material is stored outside the Git repository:

```text
~/.local/share/ft_transcendence/vault-recovery.json
```

The recovery directory is created with restrictive permissions.

This file contains sensitive initialization and recovery information and must never be committed, publicly shared, or stored in an unprotected location.

A custom recovery directory can be configured through:

```dotenv
EVALUATOR_VAULT_RECOVERY_DIR=/path/to/protected/recovery-directory
```

If Vault is already initialized but sealed, the original recovery material must be used.

Do not reinitialize Vault or remove persistent volumes as a workaround for missing recovery material.

### Network Isolation

The Docker Compose architecture isolates internal application services from direct host access.

The web gateway is the primary public-facing entry point.

The default configuration binds the gateway to:

```text
127.0.0.1
```

This configuration is intended for local development and evaluation.

Remote deployments require an appropriately configured TLS-terminating ingress, secure cookies, and production-specific security configuration.

The isolated local Vault deployment does not enable TLS internally. It must not be exposed directly to untrusted networks.

### File Upload Restrictions

The application supports configurable file upload restrictions.

| Configuration | Default Limit |
|---|---:|
| `MAX_CONTENT_LENGTH_BYTES` | 110 MiB |
| `STORAGE_MAX_AVATAR_BYTES` | 5 MiB |
| `STORAGE_MAX_PROJECT_REQUIREMENTS_BYTES` | 20 MiB |
| `STORAGE_MAX_TASK_ATTACHMENT_BYTES` | 25 MiB |
| `STORAGE_MAX_PROJECT_SUBMISSION_BYTES` | 100 MiB |

File storage is associated with application records and authorization rules.

---

## Microsoft Integration

Microsoft authentication and educational roster synchronization are optional features.

The core application can be evaluated without configuring Microsoft integration.

### Microsoft Entra Application Registration

To enable Microsoft authentication:

1. Create an application registration in Microsoft Entra ID.
2. Configure the supported account types.
3. Register a Web redirect URI.
4. Configure the required Microsoft Graph delegated permissions.
5. Create the application client secret.
6. Configure the application identifiers and store the client secret in Vault.

For a multi-tenant institutional application, select:

```text
Accounts in any organizational directory
```

For the default local deployment, register the following Web redirect URI:

```text
http://localhost:8080/auth/microsoft/callback
```

The redirect URI must correspond to the configured application public origin.

### Environment Configuration

Configure the application identifiers in `.env`:

```dotenv
MICROSOFT_TENANT_ID=organizations
MICROSOFT_CLIENT_ID=your-application-client-id
```

For a single-tenant application, replace `organizations` with the corresponding Microsoft Entra directory tenant ID.

The Microsoft client secret must be configured through Vault rather than committed to the repository or placed in the Compose environment file.

### Microsoft Graph Permissions

The integration requires the following delegated Microsoft Graph permissions:

| Permission | Purpose |
|---|---|
| `User.Read` | Access authenticated user identity information. |
| `EduRoster.ReadBasic` | Read educational classes and roster information. |

Tenant administrator consent is required for the educational roster permission.

Microsoft educational roster endpoints require a supported work or school account.

### Authentication Behavior

When Microsoft integration is configured, the login interface provides a Microsoft sign-in option.

A first-time Microsoft account is created as a student and linked to its Microsoft identity.

Instructor accounts must already be provisioned with the matching email address and instructor role.

The integration uses the MSAL authorization-code flow and encrypted token cache storage.

### Course Roster Synchronization

After signing in with Microsoft, an instructor can access the course synchronization functionality through the instructor's course interface.

Synchronization retrieves supported educational classes and class members, then creates or updates local course and enrollment records.

Synchronization does not automatically remove existing local enrollments.

---

## Development Workflow

### Backend Development

The recommended full application environment remains Docker Compose.

For local backend dependency installation and development tooling:

```bash
cd be

python3 -m venv .venv
source .venv/bin/activate

python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

For Fish shell:

```fish
source .venv/bin/activate.fish
```

Local backend execution outside Docker requires a separately configured PostgreSQL connection and application secrets.

A local `SECRET_KEY` must contain at least 32 characters.

The backend entry point is:

```text
be/run.py
```

The application factory is located in:

```text
be/app/__init__.py
```

### Frontend Development

Install the locked frontend dependencies:

```bash
cd fe
npm ci
```

Run the frontend development server:

```bash
npm run dev
```

Build the frontend:

```bash
npm run build
```

For integrated application testing, access the application through the Docker Compose web gateway rather than directly exposing the frontend or backend ports.

### Rebuilding Containers

After modifying backend dependencies:

```bash
docker compose build backend
docker compose up -d backend
```

After modifying frontend dependencies:

```bash
docker compose build frontend
docker compose up -d frontend waf
```

If Vault is sealed or the infrastructure is not healthy, rerun the evaluator setup script.

### Git Workflow

Update the local baseline:

```bash
git switch main
git pull origin main
```

Create a feature branch:

```bash
git switch -c feat/feature-name
```

Review changes:

```bash
git status
git diff
```

Commit the changes:

```bash
git add .
git commit -m "feat: implement feature"
```

Push the branch:

```bash
git push -u origin feat/feature-name
```

Create a pull request and request review before merging into `main`.

### Commit Conventions

| Prefix | Purpose |
|---|---|
| `feat:` | New functionality. |
| `fix:` | Bug fixes. |
| `docs:` | Documentation changes. |
| `refactor:` | Code restructuring. |
| `test:` | Test additions or modifications. |
| `chore:` | Maintenance and configuration changes. |

Additional development rules are documented in:

- [docs/git-rules.md](docs/git-rules.md)
- [docs/rules.md](docs/rules.md)
- [docs/api-naming-rules.md](docs/api-naming-rules.md)

---

## Testing

The project contains backend and frontend automated tests.

### Frontend Tests

From the frontend directory:

```bash
cd fe
npm ci
npm test
```

Frontend tests use Vitest, React Testing Library, and jsdom.

Verify that the frontend builds successfully:

```bash
npm run build
```

### Backend Tests

Backend tests are located in:

```text
be/tests/
```

Install the backend dependencies in an isolated Python environment before executing the test suite.

If pytest is not already available in the development environment, install it separately:

```bash
cd be
python -m pip install pytest
python -m pytest
```

Database-dependent tests require their applicable test database configuration.

Tests should not be executed against important production or evaluation records without confirming database isolation.

### Integration Testing

Start the complete application:

```bash
bash scripts/evaluator-setup.sh
```

Verify service availability:

```bash
docker compose ps
curl -f http://localhost:8080/api/healthz
```

Integration testing should cover:

- Registration and authentication.
- Password recovery.
- Role-based access restrictions.
- Course and project operations.
- Team formation.
- Real-time communication.
- Task management.
- File uploads and submissions.
- Grading and peer feedback.
- Administrative analytics.
- Database persistence.
- Vault authentication.
- WAF request handling.
- Microsoft authentication and roster synchronization when configured.

---

## Troubleshooting

### Docker Daemon Is Unavailable

Verify that Docker is running:

```bash
docker info
```

For systems using a standard systemd-managed Docker installation:

```bash
sudo systemctl status docker
```

Ensure that the current user has the required Docker access permissions.

### Application Port Is Already in Use

Inspect the default port:

```bash
ss -ltnp | grep ':8080'
```

Alternatively:

```bash
lsof -iTCP:8080 -sTCP:LISTEN
```

Stop the conflicting service or change both `WAF_HTTP_PORT` and `WAF_PUBLIC_ORIGIN` in `.env`.

Rerun:

```bash
bash scripts/evaluator-setup.sh
```

### Containers Are Not Starting

Inspect container status:

```bash
docker compose ps -a
```

Review recent logs:

```bash
docker compose logs --tail=100
```

### PostgreSQL Connection Errors

Inspect the infrastructure services:

```bash
docker compose ps postgres vault vault-init vault-agent backend
```

Review relevant logs:

```bash
docker compose logs --tail=80 postgres vault vault-init vault-agent backend
```

The PostgreSQL password and backend database credentials are provisioned through Vault.

Do not manually replace database credentials or remove persistent volumes without understanding the consequences.

### Vault Is Sealed

Rerun:

```bash
bash scripts/evaluator-setup.sh
```

The script attempts to unseal the existing Vault using its original recovery material.

If the recovery material is missing or rejected, restore the original recovery information before continuing.

### Database Migration Errors

Inspect the migration state:

```bash
docker compose exec backend python -m flask --app run db current
```

Inspect the migration heads:

```bash
docker compose exec backend python -m flask --app run db heads
```

Review migration errors before attempting manual database modifications.

### Frontend Dependencies Are Missing

Rebuild the frontend:

```bash
docker compose build frontend
docker compose up -d frontend waf
```

For local development:

```bash
cd fe
npm ci
```

### Backend Dependencies Are Missing

Activate the backend virtual environment and reinstall dependencies:

```bash
cd be
source .venv/bin/activate
python -m pip install -r requirements.txt
```

For Docker-based execution, rebuild the backend image instead.

### Microsoft Sign-In Is Unavailable

Verify:

- Microsoft application client ID.
- Tenant configuration.
- Registered redirect URI.
- Vault-stored Microsoft client secret.
- Microsoft Graph permissions.
- Tenant administrator consent.
- Application public origin.

Microsoft authentication is optional and does not prevent evaluation of the core application.

---

## Individual Contributions

The following responsibilities are based on the documented project work distribution. Each team member must confirm their completed contributions before final submission.

### Fatima Maaita — `fmaaita`

**Assigned roles:** Product Owner and Developer.

Documented responsibilities:

- Defining product requirements and acceptance criteria.
- Coordinating frontend development.
- Developing responsive application interfaces.
- Coordinating student and instructor dashboard development.
- Reviewing database requirements.
- Coordinating frontend and backend integration.
- Verifying application setup and functionality.
- Maintaining project documentation.

**Final implemented features and modules:** TODO.

**Technical challenges and resolutions:** TODO.

### Sarah — `TODO_LOGIN`

**Assigned roles:** Project Manager and Developer.

Documented responsibilities:

- Coordinating project planning and task distribution.
- Monitoring development progress.
- Managing technical dependencies and blockers.
- Implementing backend functionality.
- Coordinating role-based authorization.
- Defining dashboard API contracts.
- Participating in backend integration and testing.

**Final implemented features and modules:** TODO.

**Technical challenges and resolutions:** TODO.

### Heba — `TODO_LOGIN`

**Assigned roles:** Technical Lead and Developer.

Documented responsibilities:

- Coordinating architectural decisions.
- Establishing backend development standards.
- Developing authentication and security functionality.
- Reviewing API structure.
- Coordinating password hashing and input validation.
- Reviewing pull requests and technical implementations.
- Participating in backend testing.

**Final implemented features and modules:** TODO.

**Technical challenges and resolutions:** TODO.

### Additional Team Members

TODO: Include all remaining team members, their 42 logins, assigned roles, implemented features, modules, and technical challenges.

---

## Resources

### Frontend Development

- [React Documentation](https://react.dev/)
- [Vite Documentation](https://vite.dev/guide/)
- [Tailwind CSS Documentation](https://tailwindcss.com/docs)
- [Socket.IO Documentation](https://socket.io/docs/v4/)
- [Vitest Documentation](https://vitest.dev/)
- [React Testing Library Documentation](https://testing-library.com/docs/react-testing-library/intro/)

### Backend Development

- [Python Documentation](https://docs.python.org/3/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Werkzeug Documentation](https://werkzeug.palletsprojects.com/)
- [Flask-SQLAlchemy Documentation](https://flask-sqlalchemy.palletsprojects.com/)
- [Flask-Migrate Documentation](https://flask-migrate.readthedocs.io/)
- [Flask-SocketIO Documentation](https://flask-socketio.readthedocs.io/)
- [Flask-Sock Documentation](https://flask-sock.readthedocs.io/)
- [Flask-Limiter Documentation](https://flask-limiter.readthedocs.io/)
- [Requests Documentation](https://requests.readthedocs.io/)
- [Cryptography Documentation](https://cryptography.io/en/latest/)
- [ReportLab Documentation](https://docs.reportlab.com/)

### Database

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [SQLAlchemy Documentation](https://docs.sqlalchemy.org/)
- [Alembic Documentation](https://alembic.sqlalchemy.org/)

### Infrastructure and Security

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [ModSecurity](https://github.com/owasp-modsecurity/ModSecurity)
- [OWASP Core Rule Set](https://coreruleset.org/)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)
- [HashiCorp Vault Documentation](https://developer.hashicorp.com/vault/docs)
- [Vault AppRole Authentication](https://developer.hashicorp.com/vault/docs/auth/approle)
- [Vault Agent Documentation](https://developer.hashicorp.com/vault/docs/agent-and-proxy/agent)
- [HVAC Documentation](https://python-hvac.org/)

### Microsoft Integration

- [Microsoft Identity Platform](https://learn.microsoft.com/en-us/entra/identity-platform/)
- [Microsoft Authentication Library for Python](https://learn.microsoft.com/en-us/entra/msal/python/)
- [MSAL Authorization-Code Flow](https://learn.microsoft.com/en-us/entra/msal/python/getting-started/acquiring-tokens)
- [Microsoft Graph Documentation](https://learn.microsoft.com/en-us/graph/)
- [Microsoft Graph Education API](https://learn.microsoft.com/en-us/graph/api/resources/education-overview)
- [Microsoft Graph — List Taught Classes](https://learn.microsoft.com/en-us/graph/api/educationuser-list-taughtclasses?view=graph-rest-1.0)
- [Microsoft Graph — List Class Members](https://learn.microsoft.com/en-us/graph/api/educationclass-list-members?view=graph-rest-1.0)

### Internal Project Documentation

| Document | Description |
|---|---|
| [Architecture](docs/Architecture.md) | Application architecture and organization. |
| [Foundations](docs/foundations.md) | Authentication, authorization, storage, and foundational decisions. |
| [API Naming Rules](docs/api-naming-rules.md) | API endpoint naming conventions. |
| [Database Migrations](docs/database-migration.md) | Database migration procedures. |
| [Git Rules](docs/git-rules.md) | Version control and collaboration rules. |
| [Project Rules](docs/rules.md) | General development standards. |
| [WAF Documentation](docs/waf.md) | Web gateway and firewall configuration. |
| [Evaluator Setup Script](scripts/evaluator-setup.sh) | Automated application setup and verification. |

### Artificial Intelligence Usage

Artificial intelligence tools were used to assist with project documentation and technical review.

ChatGPT was used to:

- Review the repository structure and dependency configuration.
- Review the official ft_transcendence subject requirements.
- Organize and update the README documentation.
- Document the application architecture and database relationships.
- Identify candidate modules based on repository functionality.
- Improve installation and evaluation instructions.

TODO: Document all additional AI-assisted development activities, including the tools used, the specific features or components affected, generated or modified code, debugging assistance, testing assistance, and how the team verified the resulting work.

All team members are responsible for understanding, reviewing, testing, and explaining the code and technical decisions associated with their contributions.

---

## Known Limitations

- The default deployment is intended for local development and evaluation.
- Remote deployment requires additional TLS and production infrastructure configuration.
- Microsoft authentication and roster synchronization require external Microsoft Entra configuration and appropriate tenant consent.
- Microsoft roster synchronization does not automatically remove existing local enrollments.
- The demonstration seeder does not automatically create an administrator account.
- Vault recovery material must be preserved to recover an existing initialized Vault.
- Module point eligibility depends on successful demonstration of all applicable subject requirements.

---

## License

This project was developed as part of the 42 curriculum for educational purposes.
