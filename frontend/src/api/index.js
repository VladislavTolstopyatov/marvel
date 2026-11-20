import client from './client'

/**
 * multipart-запрос для create/update сущностей с файлом:
 * часть `request` — JSON с полями сущности, часть `file` — картинка или аудио.
 */
function multipart(data, file) {
  const form = new FormData()
  form.append('request', new Blob([JSON.stringify(data)], { type: 'application/json' }))
  if (file) {
    form.append('file', file)
  }
  return form
}

// ---------- auth ----------
export const authApi = {
  login: (data) => client.post('/auth/login', data).then(r => r.data),
  register: (data) => client.post('/auth/register', data).then(r => r.data),
  me: () => client.get('/auth/me').then(r => r.data)
}

// ---------- movies ----------
export const moviesApi = {
  list: () => client.get('/movies').then(r => r.data),
  chronology: () => client.get('/movies/chronology').then(r => r.data),
  bySlug: (slug) => client.get(`/movies/by-slug/${slug}`).then(r => r.data),
  byId: (id) => client.get(`/movies/${id}`).then(r => r.data),
  slugExists: (slug) => client.get('/movies/slug-exists', { params: { slug } }).then(r => r.data),
  create: (data, file) => client.post('/movies', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/movies/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/movies/${id}`)
}

// ---------- movie images ----------
export const movieImagesApi = {
  list: (movieId) => client.get(`/movies/${movieId}/images`).then(r => r.data),
  primary: (movieId, role = 'POSTER') => client.get(`/movies/${movieId}/images/primary`, { params: { role } }).then(r => r.data).catch(() => null),
  create: (data, file) => client.post('/movie-images', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/movie-images/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/movie-images/${id}`)
}

// ---------- movie facts ----------
export const factsApi = {
  all: () => client.get('/movie-facts').then(r => r.data),
  byMovie: (movieId) => client.get(`/movies/${movieId}/facts`).then(r => r.data),
  create: (data) => client.post('/movie-facts', data).then(r => r.data),
  update: (id, data) => client.put(`/movie-facts/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/movie-facts/${id}`)
}

// ---------- movie relations ----------
export const movieRelationsApi = {
  byMovie: (movieId) => client.get(`/movies/${movieId}/relations`).then(r => r.data),
  create: (data) => client.post('/movie-relations', data).then(r => r.data),
  update: (data) => client.put('/movie-relations', data).then(r => r.data),
  remove: (movieId, relatedMovieId) => client.delete(`/movies/${movieId}/relations/${relatedMovieId}`)
}

// ---------- characters ----------
export const charactersApi = {
  list: () => client.get('/characters').then(r => r.data),
  bySlug: (slug) => client.get(`/characters/by-slug/${slug}`).then(r => r.data),
  byId: (id) => client.get(`/characters/${id}`).then(r => r.data),
  slugExists: (slug) => client.get('/characters/slug-exists', { params: { slug } }).then(r => r.data),
  create: (data, file) => client.post('/characters', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/characters/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/characters/${id}`)
}

// ---------- character images / aliases / relations ----------
export const characterImagesApi = {
  list: (characterId) => client.get(`/characters/${characterId}/images`).then(r => r.data),
  primary: (characterId) => client.get(`/characters/${characterId}/images/primary`).then(r => r.data).catch(() => null),
  create: (data, file) => client.post('/character-images', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/character-images/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/character-images/${id}`)
}

export const aliasesApi = {
  list: (characterId) => client.get(`/characters/${characterId}/aliases`).then(r => r.data),
  create: (data) => client.post('/character-aliases', data).then(r => r.data),
  update: (id, data) => client.put(`/character-aliases/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/character-aliases/${id}`)
}

export const characterRelationsApi = {
  byCharacter: (characterId) => client.get(`/characters/${characterId}/relations`).then(r => r.data),
  diagram: (characterId) => client.get(`/characters/${characterId}/diagram`).then(r => r.data),
  create: (data) => client.post('/character-relations', data).then(r => r.data),
  update: (id, data) => client.put(`/character-relations/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/character-relations/${id}`)
}

// ---------- soundtracks & tracks ----------
export const soundtracksApi = {
  all: () => client.get('/soundtracks').then(r => r.data),
  byMovie: (movieId) => client.get(`/movies/${movieId}/soundtracks`).then(r => r.data),
  create: (data, file) => client.post('/soundtracks', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/soundtracks/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/soundtracks/${id}`)
}

export const tracksApi = {
  bySoundtrack: (soundtrackId) => client.get(`/soundtracks/${soundtrackId}/tracks`).then(r => r.data),
  create: (data, file) => client.post('/tracks', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/tracks/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/tracks/${id}`)
}

// ---------- people ----------
export const peopleApi = {
  list: () => client.get('/people').then(r => r.data),
  bySlug: (slug) => client.get(`/people/by-slug/${slug}`).then(r => r.data),
  byId: (id) => client.get(`/people/${id}`).then(r => r.data),
  create: (data, file) => client.post('/people', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/people/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/people/${id}`)
}

export const personImagesApi = {
  list: (personId) => client.get(`/people/${personId}/images`).then(r => r.data),
  primary: (personId) => client.get(`/people/${personId}/images/primary`).then(r => r.data).catch(() => null),
  create: (data, file) => client.post('/person-images', multipart(data, file)).then(r => r.data),
  update: (id, data, file) => client.put(`/person-images/${id}`, multipart(data, file)).then(r => r.data),
  remove: (id) => client.delete(`/person-images/${id}`)
}

// ---------- cast & crew ----------
export const castApi = {
  byMovie: (movieId) => client.get(`/movies/${movieId}/cast`).then(r => r.data),
  byPerson: (personId) => client.get(`/people/${personId}/cast`).then(r => r.data),
  byCharacter: (characterId) => client.get(`/characters/${characterId}/cast`).then(r => r.data),
  create: (data) => client.post('/cast', data).then(r => r.data),
  update: (id, data) => client.put(`/cast/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/cast/${id}`)
}

export const crewApi = {
  byMovie: (movieId) => client.get(`/movies/${movieId}/crew`).then(r => r.data),
  byPerson: (personId) => client.get(`/people/${personId}/crew`).then(r => r.data),
  create: (data) => client.post('/crew', data).then(r => r.data),
  update: (id, data) => client.put(`/crew/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/crew/${id}`)
}

// ---------- справочники ----------
export const phasesApi = {
  list: () => client.get('/phases').then(r => r.data),
  create: (data) => client.post('/phases', data).then(r => r.data),
  update: (id, data) => client.put(`/phases/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/phases/${id}`)
}

export const genresApi = {
  list: () => client.get('/genres').then(r => r.data),
  create: (data) => client.post('/genres', data).then(r => r.data),
  update: (id, data) => client.put(`/genres/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/genres/${id}`)
}

export const crewRolesApi = {
  list: () => client.get('/crew-roles').then(r => r.data),
  create: (data) => client.post('/crew-roles', data).then(r => r.data),
  update: (id, data) => client.put(`/crew-roles/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/crew-roles/${id}`)
}

// ---------- media (метаданные и раздача байтов) ----------
export const mediaApi = {
  list: () => client.get('/media').then(r => r.data),
  byId: (id) => client.get(`/media/${id}`).then(r => r.data),
  contentUrl: (mediaId) => `/api/media/${mediaId}/content`,
  remove: (id) => client.delete(`/media/${id}`)
}

// ---------- users ----------
export const usersApi = {
  list: () => client.get('/users').then(r => r.data),
  create: (data) => client.post('/users', data).then(r => r.data),
  update: (id, data) => client.put(`/users/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/users/${id}`)
}
