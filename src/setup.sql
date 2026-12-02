-- 1. TABELA DE ORGANIZAÇÕES
CREATE TABLE IF NOT EXISTS public.organization (
    organization_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    contact_email VARCHAR(255) NOT NULL,
    logo_filename VARCHAR(255) NOT NULL
);

INSERT INTO public.organization (name, description, contact_email, logo_filename)
VALUES
    ('BrightFuture Builders', 'A nonprofit focused on improving community infrastructure through sustainable construction projects.', 'info@brightfuturebuilders.org', 'brightfuture-logo.png'),
    ('GreenHarvest Growers', 'An urban farming collective promoting food sustainability and education in local neighborhoods.', 'contact@greenharvest.org', 'greenharvest-logo.png'),
    ('UnityServe Volunteers', 'A volunteer coordination group supporting local charities and service initiatives.', 'hello@unityserve.org', 'unityserve-logo.png')
ON CONFLICT DO NOTHING;

-- 2. TABELA DE PROJETOS
CREATE TABLE IF NOT EXISTS public.project (
    project_id SERIAL PRIMARY KEY,
    organization_id INTEGER NOT NULL REFERENCES public.organization(organization_id),
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    location VARCHAR(255) NOT NULL,
    date DATE NOT NULL
);

INSERT INTO public.project (organization_id, title, description, location, date)
VALUES
    (1, 'Community Park Renovation', 'Repair benches and improve paths in a community park.', 'Central Community Park', '2026-11-10'),
    (1, 'School Painting Day', 'Paint classrooms and refresh school common areas.', 'Sunrise Community School', '2026-11-14'),
    (1, 'Accessible Ramp Construction', 'Build an access ramp at a neighborhood community center.', 'Hope Community Center', '2026-11-18'),
    (1, 'Playground Restoration', 'Repair playground equipment and improve the play area.', 'Riverside Playground', '2026-11-21'),
    (1, 'Community Library Repairs', 'Repair bookshelves and improve the reading space.', 'Neighborhood Library', '2026-11-28'),
    (2, 'Community Vegetable Garden', 'Plant vegetables to support local families.', 'Green Valley Garden', '2026-11-11'),
    (2, 'Composting Workshop', 'Teach residents how to compost household food scraps.', 'Urban Farming Center', '2026-11-15'),
    (2, 'Fruit Tree Planting', 'Plant fruit trees in shared neighborhood spaces.', 'Eastside Community Square', '2026-11-19'),
    (2, 'School Garden Project', 'Help students plant and care for a school garden.', 'Sunrise Community School', '2026-11-22'),
    (2, 'Local Harvest Distribution', 'Harvest and distribute fresh produce to local families.', 'GreenHarvest Distribution Center', '2026-11-29'),
    (3, 'Food Donation Drive', 'Collect and organize food donations for local families.', 'Hope Community Center', '2026-11-12'),
    (3, 'Senior Support Day', 'Visit older adults and help with everyday tasks.', 'Sunshine Senior Center', '2026-11-16'),
    (3, 'Neighborhood Cleanup', 'Collect litter and clean shared neighborhood spaces.', 'Riverside Neighborhood', '2026-11-20'),
    (3, 'Clothing Donation Sorting', 'Sort donated clothing for distribution to people in need.', 'UnityServe Donation Center', '2026-11-23'),
    (3, 'Children Reading Day', 'Read stories and organize educational activities for children.', 'Neighborhood Library', '2026-11-30')
ON CONFLICT DO NOTHING;

-- 3. TABELA DE CATEGORIAS
CREATE TABLE IF NOT EXISTS public.category (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE
);

INSERT INTO public.category (name) VALUES 
    ('Community Service'),
    ('Education'),
    ('Environment')
ON CONFLICT (name) DO NOTHING;

-- 4. TABELA DE RELAÇÃO PROJETO-CATEGORIA
CREATE TABLE IF NOT EXISTS public.project_category (
    project_id INTEGER REFERENCES public.project(project_id),
    category_id INTEGER REFERENCES public.category(category_id),
    PRIMARY KEY (project_id, category_id)
);

INSERT INTO public.project_category (project_id, category_id) VALUES 
    (1, 1), (2, 2), (3, 1), (4, 1), (5, 1),
    (6, 3), (7, 3), (8, 3), (9, 2), (9, 3),
    (10, 1), (11, 1), (12, 1), (13, 1), (14, 2), (15, 3)
ON CONFLICT DO NOTHING;

-- 5. TABELA DE ROLES (PERFIS DE ACESSO)
CREATE TABLE IF NOT EXISTS public.roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    role_description TEXT
);

INSERT INTO public.roles (role_name, role_description) VALUES 
    ('user', 'Standard user with basic access'),
    ('admin', 'Administrator with full system access')
ON CONFLICT (role_name) DO NOTHING;

-- 6. TABELA DE UTILIZADORES (USERS)
CREATE TABLE IF NOT EXISTS public.users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role_id INTEGER REFERENCES public.roles(role_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- 7. TABELA DE VOLUNTÁRIOS POR PROJETO (M:N)
CREATE TABLE IF NOT EXISTS public.project_volunteers (
    user_id INTEGER NOT NULL REFERENCES public.users(user_id) ON DELETE CASCADE,
    project_id INTEGER NOT NULL REFERENCES public.project(project_id) ON DELETE CASCADE,
    volunteered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, project_id)
);