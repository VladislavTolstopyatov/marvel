package com.example.marvel.repository;

import com.example.marvel.entity.CharacterRelation;
import com.example.marvel.entity.CharacterRelationKind;
import com.example.marvel.entity.MarvelCharacter;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import static org.assertj.core.api.Assertions.assertThat;

class CharacterRelationRepositoryTest extends RepositoryIntegrationTest {

    @Autowired
    private CharacterRelationRepository relations;

    @Autowired
    private MarvelCharacterRepository characters;

    @Test
    void buildsDiagramEdgesInBothDirections() {
        MarvelCharacter stark = characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        MarvelCharacter peter = characters.save(CatalogFixtures.character("t-peter-parker", "Peter Parker"));
        MarvelCharacter pepper = characters.save(CatalogFixtures.character("t-pepper-potts", "Pepper Potts"));
        relations.save(relation(stark, peter, CharacterRelationKind.MENTOR));
        relations.save(relation(pepper, stark, CharacterRelationKind.FAMILY));

        assertThat(relations.findByCharacterId(stark.getId()))
                .extracting(CharacterRelation::getRelation)
                .containsExactly(CharacterRelationKind.MENTOR);
        assertThat(relations.findDiagramEdges(stark.getId()))
                .extracting(CharacterRelation::getRelation)
                .containsExactlyInAnyOrder(CharacterRelationKind.MENTOR, CharacterRelationKind.FAMILY);
    }

    @Test
    void adminCanDeleteRelation() {
        MarvelCharacter stark = characters.save(CatalogFixtures.character("t-tony-stark", "Tony Stark"));
        MarvelCharacter peter = characters.save(CatalogFixtures.character("t-peter-parker", "Peter Parker"));
        CharacterRelation mentor = relations.save(relation(stark, peter, CharacterRelationKind.MENTOR));

        relations.deleteById(mentor.getId());

        assertThat(relations.findDiagramEdges(stark.getId())).isEmpty();
    }

    private static CharacterRelation relation(MarvelCharacter from, MarvelCharacter to, CharacterRelationKind kind) {
        CharacterRelation relation = new CharacterRelation();
        relation.setCharacter(from);
        relation.setRelatedCharacter(to);
        relation.setRelation(kind);
        return relation;
    }
}
