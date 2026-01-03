const crudOperations = require('../utils/crudOperations');
const Module = require('../models/moduleSchema');

// Controller: create a new module
const createModule = async (req, res, next) => {
  try {
    const created = await crudOperations.create(Module, req.body);
    res.status(201).json({ data: created });
  } catch (error) {
    next(error);
  }
};

// Controller: list modules
const fetchModules = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.skillPathId) filter.skillPathId = req.query.skillPathId;
    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { displayOrder: 1 };
    
    const items = await crudOperations.list(Module, filter, {
      skip,
      limit,
      sort,
      populate: 'skillPathId'
    });
    res.json({ data: items });
  } catch (error) {
    next(error);
  }
};

// Controller: get one module
const fetchModule = async (req, res, next) => {
  try {
    const item = await crudOperations.getById(Module, req.params.id, {
      populate: 'skillPathId'
    });
    res.json({ data: item });
  } catch (error) {
    next(error);
  }
};

// Controller: update a module
const updateModule = async (req, res, next) => {
  try {
    const updated = await crudOperations.updateById(Module, req.params.id, req.body);
    res.json({ data: updated });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a module
const deleteModule = async (req, res, next) => {
  try {
    await crudOperations.deleteById(Module, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createModule,
  fetchModules,
  fetchModule,
  updateModule,
  deleteModule
};
