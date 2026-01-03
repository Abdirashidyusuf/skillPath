const crudOperations = require('../utils/crudOperations');
const UserResourceStatus = require('../models/userResourceStatusSchema');

// Controller: create a new user resource status
const createUserResourceStatus = async (req, res, next) => {
  try {
    // Check if status already exists for this user and resource
    const existing = await UserResourceStatus.findOne({
      userId: req.body.userId,
      resourceId: req.body.resourceId
    });

    if (existing) {
      const error = new Error('User resource status already exists');
      error.statusCode = 409;
      throw error;
    }

    // Set completedAt if status is completed
    const statusData = { ...req.body };
    if (statusData.status === 'completed' && !statusData.completedAt) {
      statusData.completedAt = new Date();
    }
    statusData.lastUpdated = new Date();

    const userResourceStatus = await crudOperations.create(
      UserResourceStatus,
      statusData
    );
    res.status(201).json({ data: userResourceStatus });
  } catch (error) {
    next(error);
  }
};

// Controller: get all user resource statuses
const fetchUserResourceStatuses = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.userId) filter.userId = req.query.userId;
    if (req.query.resourceId) filter.resourceId = req.query.resourceId;
    if (req.query.status) filter.status = req.query.status;

    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { lastUpdated: -1, createdAt: -1 };

    const userResourceStatuses = await crudOperations.list(
      UserResourceStatus,
      filter,
      {
        skip,
        limit,
        sort,
        populate: ['userId', 'resourceId']
      }
    );
    res.json({ data: userResourceStatuses });
  } catch (error) {
    next(error);
  }
};

// Controller: get one user resource status by id
const fetchUserResourceStatus = async (req, res, next) => {
  try {
    const userResourceStatus = await crudOperations.getById(
      UserResourceStatus,
      req.params.id,
      {
        populate: ['userId', 'resourceId']
      }
    );
    res.json({ data: userResourceStatus });
  } catch (error) {
    next(error);
  }
};

// Controller: update a user resource status
const updateUserResourceStatus = async (req, res, next) => {
  try {
    const updates = { ...req.body };

    // Update lastUpdated timestamp
    updates.lastUpdated = new Date();

    // Set completedAt if status is being changed to completed
    if (updates.status === 'completed' && !updates.completedAt) {
      updates.completedAt = new Date();
    }

    // Clear completedAt if status is changed from completed
    if (updates.status && updates.status !== 'completed') {
      updates.completedAt = null;
    }

    const userResourceStatus = await crudOperations.updateById(
      UserResourceStatus,
      req.params.id,
      updates
    );
    res.json({ data: userResourceStatus });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a user resource status
const deleteUserResourceStatus = async (req, res, next) => {
  try {
    await crudOperations.deleteById(UserResourceStatus, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createUserResourceStatus,
  fetchUserResourceStatuses,
  fetchUserResourceStatus,
  updateUserResourceStatus,
  deleteUserResourceStatus
};
