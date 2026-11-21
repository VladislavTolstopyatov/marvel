import { defineStore } from 'pinia'
import { moviesApi, peopleApi, charactersApi, phasesApi, genresApi, crewRolesApi } from '../api'

/**
 * Справочники для подстановки имён по id (каст, крю, саундтреки и т.д.).
 * Данные кешируются при первой загрузке за сессию.
 */
export const useCatalogStore = defineStore('catalog', {
  state: () => ({
    _movies: null,
    _people: null,
    _characters: null,
    _phases: null,
    _genres: null,
    _crewRoles: null
  }),
  getters: {
    movies: (s) => s._movies || [],
    people: (s) => s._people || [],
    characters: (s) => s._characters || [],
    phases: (s) => s._phases || [],
    genres: (s) => s._genres || [],
    crewRoles: (s) => s._crewRoles || []
  },
  actions: {
    async ensureMovies() {
      if (!this._movies) this._movies = await moviesApi.list()
      return this._movies
    },
    async ensurePeople() {
      if (!this._people) this._people = await peopleApi.list()
      return this._people
    },
    async ensureCharacters() {
      if (!this._characters) this._characters = await charactersApi.list()
      return this._characters
    },
    async ensurePhases() {
      if (!this._phases) this._phases = await phasesApi.list()
      return this._phases
    },
    async ensureGenres() {
      if (!this._genres) this._genres = await genresApi.list()
      return this._genres
    },
    async ensureCrewRoles() {
      if (!this._crewRoles) this._crewRoles = await crewRolesApi.list()
      return this._crewRoles
    },
    movieTitle(id) {
      return this.movies.find(m => m.id === id)?.title || `Фильм #${id}`
    },
    personName(id) {
      return this.people.find(p => p.id === id)?.fullName || `Человек #${id}`
    },
    characterName(id) {
      return this.characters.find(c => c.id === id)?.name || `Персонаж #${id}`
    },
    personSlug(id) {
      return this.people.find(p => p.id === id)?.slug || null
    },
    characterSlug(id) {
      return this.characters.find(c => c.id === id)?.slug || null
    },
    phaseName(id) {
      return this.phases.find(p => p.id === id)?.name || null
    },
    crewRoleTitle(id) {
      return this.crewRoles.find(r => r.id === id)?.title || `Роль #${id}`
    },
    /** Сброс кеша после изменения данных в админке */
    invalidate() {
      this._movies = null
      this._people = null
      this._characters = null
      this._phases = null
      this._genres = null
      this._crewRoles = null
    }
  }
})
