import client from './client'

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
  create: (data) => client.post('/movies', data).then(r => r.data),
  update: (id, data) => client.put(`/movies/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/movies/${id}`)
}

// ---------- movie images ----------
export const movieImagesApi = {
  list: (movieId) => client.get(`/movies/${movieId}/images`).then(r => r.data),
  primary: (movieId) => client.get(`/movies/${movieId}/images/primary`).then(r => r.data).catch(() => null),
  create: (data) => client.post('/movie-images', data).then(r => r.data),
  update: (id, data) => client.put(`/movie-images/${id}`, data).then(r => r.data),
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
  create: (data) => client.post('/characters', data).then(r => r.data),
  update: (id, data) => client.put(`/characters/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/characters/${id}`)
}

// ---------- character images / aliases / relations ----------
export const characterImagesApi = {
  list: (characterId) => client.get(`/characters/${characterId}/images`).then(r => r.data),
  primary: (characterId) => client.get(`/characters/${characterId}/images/primary`).then(r => r.data).catch(() => null),
  create: (data) => client.post('/character-images', data).then(r => r.data),
  update: (id, data) => client.put(`/character-images/${id}`, data).then(r => r.data),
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
  create: (data) => client.post('/soundtracks', data).then(r => r.data),
  update: (id, data) => client.put(`/soundtracks/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/soundtracks/${id}`)
}

export const tracksApi = {
  bySoundtrack: (soundtrackId) => client.get(`/soundtracks/${soundtrackId}/tracks`).then(r => r.data),
  create: (data) => client.post('/tracks', data).then(r => r.data),
  update: (id, data) => client.put(`/tracks/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/tracks/${id}`)
}

// ---------- people ----------
export const peopleApi = {
  list: () => client.get('/people').then(r => r.data),
  bySlug: (slug) => client.get(`/people/by-slug/${slug}`).then(r => r.data),
  byId: (id) => client.get(`/people/${id}`).then(r => r.data),
  create: (data) => client.post('/people', data).then(r => r.data),
  update: (id, data) => client.put(`/people/${id}`, data).then(r => r.data),
  remove: (id) => client.delete(`/people/${id}`)
}

export const personImagesApi = {
  list: (personId) => client.get(`/people/${personId}/images`).then(r => r.data),
  primary: (personId) => client.get(`/people/${personId}/images/primary`).then(r => r.data).catch(() => null),
  create: (data) => client.post('/person-images', data).then(r => r.data),
  update: (id, data) => client.put(`/person-images/${id}`, data).then(r => r.data),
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

// ---------- media ----------
export const mediaApi = {
  list: () => client.get('/media').then(r => r.data),
  byId: (id) => client.get(`/media/${id}`).then(r => r.data),
  upload: (file) => {
    const form = new FormData()
    form.append('file', file)
    return client.post('/media/upload', form, {
      headers: { 'Content-Type': 'multipart/form-data' }
    }).then(r => r.data)
  },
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
