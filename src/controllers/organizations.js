// ============================================================================
// 1. IMPORTAÇÕES (Validação e Models)
// ============================================================================
import { body, validationResult } from 'express-validator';
import { getProjectsByOrganizationId } from '../models/projects.js';
import {
  getAllOrganizations,
  getOrganizationDetails,
  createOrganization,
  updateOrganization
} from '../models/organizations.js';

// ============================================================================
// 2. REGRAS DE VALIDAÇÃO (Middleware do express-validator)
// ============================================================================
const organizationValidation = [
  body('name')
    .trim()
    .notEmpty()
    .withMessage('Organization name is required')
    .isLength({ min: 3, max: 150 })
    .withMessage('Organization name must be between 3 and 150 characters'),
  body('description')
    .trim()
    .notEmpty()
    .withMessage('Organization description is required')
    .isLength({ max: 500 })
    .withMessage('Organization description cannot exceed 500 characters'),
  body('contactEmail')
    .normalizeEmail()
    .notEmpty()
    .withMessage('Contact email is required')
    .isEmail()
    .withMessage('Please provide a valid email address')
];

// ============================================================================
// 3. LISTAGEM DE ORGANIZAÇÕES (GET /organizations)
// ============================================================================
const showOrganizationsPage = async (req, res) => {
  const organizations = await getAllOrganizations();
  const title = 'Our Partner Organizations';
  res.render('organizations', { title, organizations });
};

// ============================================================================
// 4. DETALHES DE UMA ORGANIZAÇÃO (GET /organization/:id)
// ============================================================================
const showOrganizationDetailsPage = async (req, res) => {
  const organizationId = req.params.id;
  const organizationDetails = await getOrganizationDetails(organizationId);
  const projects = await getProjectsByOrganizationId(organizationId);
  const title = 'Organization Details';

  res.render('organization', { title, organizationDetails, projects });
};

// ============================================================================
// 5. FORMULÁRIO DE NOVA ORGANIZAÇÃO (GET /new-organization)
// ============================================================================
const showNewOrganizationForm = async (req, res) => {
  const title = 'Add New Organization';
  res.render('new-organization', { title });
};

// ============================================================================
// 6. PROCESSAMENTO DE CRIAÇÃO (POST /new-organization)
// ============================================================================
const processNewOrganizationForm = async (req, res) => {
  // Verifica erros de validação
  const results = validationResult(req);
  if (!results.isEmpty()) {
    results.array().forEach((error) => {
      req.flash('error', error.msg);
    });

    return res.redirect('/new-organization');
  }

  // Extrai os dados enviados pelo formulário (req.body)
  const { name, description, contactEmail } = req.body;
  const logoFilename = 'placeholder-logo.png';

  // Insere no banco de dados e redireciona com mensagem de sucesso
  const organizationId = await createOrganization(name, description, contactEmail, logoFilename);

  req.flash('success', 'Organization added successfully!');
  res.redirect(`/organization/${organizationId}`);
};

// ============================================================================
// 7. FORMULÁRIO DE EDIÇÃO (GET /edit-organization/:id)
// ============================================================================
const showEditOrganizationForm = async (req, res) => {
  const organizationId = req.params.id;
  const organizationDetails = await getOrganizationDetails(organizationId);
  const title = 'Edit Organization';
  res.render('edit-organization', { title, organizationDetails });
};

// ============================================================================
// 8. PROCESSAMENTO DE EDIÇÃO (POST /edit-organization/:id)
// ============================================================================
const processEditOrganizationForm = async (req, res) => {
  // Verifica erros de validação
  const results = validationResult(req);
  if (!results.isEmpty()) {
    results.array().forEach((error) => {
      req.flash('error', error.msg);
    });

    return res.redirect('/edit-organization/' + req.params.id);
  }

  
  const organizationId = req.params.id;
  const { name, description, contactEmail, logoFilename } = req.body;

  
  await updateOrganization(organizationId, name, description, contactEmail, logoFilename);

  req.flash('success', 'Organization updated successfully!');
  res.redirect(`/organization/${organizationId}`);
};

// ============================================================================
// 9. EXPORTAÇÃO DAS FUNÇÕES E VALIDAÇÕES
// ============================================================================
export {
  showOrganizationsPage,
  showOrganizationDetailsPage,
  showNewOrganizationForm,
  processNewOrganizationForm,
  organizationValidation,
  showEditOrganizationForm,
  processEditOrganizationForm
};