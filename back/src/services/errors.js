class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const bad = (message) => new ApiError(400, message);
const notFound = (message = 'Мэдээлэл олдсонгүй.') => new ApiError(404, message);
const conflict = (message) => new ApiError(409, message);

module.exports = { ApiError, bad, notFound, conflict };
